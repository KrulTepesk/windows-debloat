#region registro / powercfg / backup

function Set-Reg($p, $n, $tipo, $v) {
    if ($tipo -in 'Unknown', 'None') { $tipo = 'Binary' }
    if (-not (Test-Path -LiteralPath $p)) { New-Item -Path $p -Force -ErrorAction Stop | Out-Null }
    if ($tipo -eq 'Binary') { $v = [byte[]]@($v) }
    if ($tipo -eq 'MultiString') { $v = [string[]]@($v) }
    New-ItemProperty -LiteralPath $p -Name $n -PropertyType $tipo -Value $v -Force -ErrorAction Stop | Out-Null
}
function Del-Reg($p, $n) { Remove-ItemProperty -LiteralPath $p -Name $n -Force -ErrorAction SilentlyContinue }

function Get-Reg($p, $n) {
    $k = Get-Item -LiteralPath $p -ErrorAction SilentlyContinue
    if ($k -and ($k.GetValueNames() -contains $n)) {
        return @{ Exists = $true; Type = $k.GetValueKind($n).ToString(); Value = $k.GetValue($n, $null, 'DoNotExpandEnvironmentNames') }
    }
    @{ Exists = $false }
}

# powercfg /qh mostra ate as opcoes escondidas. o texto muda conforme o idioma,
# mas os dois ultimos 0x.... sao sempre o valor AC e o DC, entao pego o penultimo
function Plano-Atual { if ("$(powercfg /getactivescheme)" -match $rxGuid) { $matches[1].ToLower() } }
function Plano-Existe($g) { $g -and ((powercfg -list) -join ' ') -match [regex]::Escape($g) }

# cada chamada do powercfg leva um tempinho e a tela fica parada esperando.
# entao le o plano INTEIRO numa chamada so e guarda. qualquer mudanca de energia limpa o cache
$global:cachePwr = @{}
function Limpa-CachePwr { $global:cachePwr = @{} }

function Le-Plano($plano) {
    if ($cachePwr.ContainsKey($plano)) { return $cachePwr[$plano] }
    $m = @{}; $sub = $null; $cfg = $null; $vals = New-Object System.Collections.ArrayList
    foreach ($l in @(powercfg /qh $plano 2>$null)) {
        if ($l -match $rxGuid) {
            $g = $matches[1].ToLower()
            $rec = $l.Length - $l.TrimStart().Length
            if ($rec -lt 2) { continue }                       # linha do proprio plano
            if ($cfg -and $vals.Count -ge 2) { $m["$sub|$cfg"] = $vals[$vals.Count - 2] }
            $vals.Clear()
            if ($rec -ge 4) { $cfg = $g } else { $sub = $g; $cfg = $null }
        } elseif ($cfg -and $l -match '0x([0-9a-fA-F]{8})') {
            [void]$vals.Add([Convert]::ToInt32($matches[1], 16))
        }
    }
    if ($cfg -and $vals.Count -ge 2) { $m["$sub|$cfg"] = $vals[$vals.Count - 2] }
    $cachePwr[$plano] = $m
    $m
}

function Get-Pwr($sub, $cfg, $plano = 'scheme_current') {
    $m = Le-Plano $plano
    $k = "$sub|$cfg".ToLower()
    if ($m.ContainsKey($k)) { return $m[$k] }
    # nao achou no plano inteiro (opcao que nao existe ou formato diferente): pergunta so essa opcao
    $txt = (powercfg /qh $plano $sub $cfg 2>$null) -join "`n"
    $x = [regex]::Matches($txt, '0x[0-9a-fA-F]{8}')
    if ($x.Count -ge 2) { return [Convert]::ToInt32($x[$x.Count - 2].Value, 16) }
    $null
}
function Set-Pwr($sub, $cfg, $v, $plano = 'scheme_current') {
    Limpa-CachePwr
    powercfg /setacvalueindex $plano $sub $cfg $v 2>$null | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "o Windows recusou a opção de energia $cfg" }
    powercfg /setactive scheme_current | Out-Null
}
function Ativa-Plano($g) { Limpa-CachePwr; powercfg -setactive $g | Out-Null }

# acha (ou cria uma vez so) o plano Desempenho Maximo. guarda o GUID pra nao depender do idioma
function Plano-Max {
    $g = $null
    if (Test-Path $arqPlano) { $g = "$(Get-Content $arqPlano -Raw)".Trim().ToLower() }
    if (Plano-Existe $g) { return $g }
    $l = powercfg -list | Where-Object { $_ -match 'Ultimate|Desempenho M' } | Select-Object -First 1
    if (-not ("$l" -match $rxGuid)) { $l = powercfg -duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61 2>$null }
    if (-not ("$l" -match $rxGuid)) { return $null }
    $g = $matches[1].ToLower()
    Set-Content $arqPlano $g
    $g
}

# cada otimizacao devolve uma lista desses aqui
function regv($p, $n, $tipo, $v, $padrao) { [pscustomobject]@{ K = 'reg'; P = $p; N = $n; T = $tipo; V = $v; D = $padrao } }
function pwrv($sub, $cfg, $v) { [pscustomobject]@{ K = 'pwr'; S = $sub; G = $cfg; V = $v; D = $null } }

# opcao de energia vale por plano, entao o plano entra na chave do backup
function chave($e) { if ($e.K -eq 'pwr') { "pwr|$(Plano-Atual)|$($e.S)|$($e.G)" } else { "$($e.P)|$($e.N)" } }
function chaves-pwr($e) { @(@($Bkp.Keys) | Where-Object { $_ -like "pwr|*|$($e.S)|$($e.G)" -or $_ -eq "pwr|$($e.S)|$($e.G)" }) }

function ler($e) {
    if ($e.K -eq 'pwr') {
        $v = Get-Pwr $e.S $e.G
        if ($null -eq $v) { return @{ Exists = $false } }
        return @{ Exists = $true; Type = 'pwr'; Value = $v; Plano = (Plano-Atual) }
    }
    Get-Reg $e.P $e.N
}
function gravar($e) {
    if ($e.K -eq 'pwr') { Set-Pwr $e.S $e.G $e.V } else { Set-Reg $e.P $e.N $e.T $e.V }
}
function voltar($e, $orig) {
    if ($e.K -eq 'pwr') {
        if (-not $orig.Exists) { return }
        $pl = $(if ($orig.Plano) { $orig.Plano } else { 'scheme_current' })
        if ($orig.Plano -and -not (Plano-Existe $orig.Plano)) { return }   # plano foi apagado, nao tem onde voltar
        Set-Pwr $e.S $e.G $orig.Value $pl
        return
    }
    if ($orig.Exists) { Set-Reg $e.P $e.N $orig.Type $orig.Value } else { Del-Reg $e.P $e.N }
}
# usado so quando nao tem backup (ex: aplicou com versao antiga)
function padrao($e) {
    if ($e.K -eq 'pwr') { return }
    if ($null -eq $e.D) { Del-Reg $e.P $e.N } else { Set-Reg $e.P $e.N $e.T $e.D }
}
function confere($e) {
    if ($e.K -eq 'pwr') { return ("$(Get-Pwr $e.S $e.G)" -eq "$($e.V)") }
    $k = Get-Item -LiteralPath $e.P -ErrorAction SilentlyContinue
    if (-not $k -or -not ($k.GetValueNames() -contains $e.N)) { return $false }
    "$($k.GetValue($e.N))" -eq "$($e.V)"
}

function Carrega-Backup {
    $global:Bkp = [ordered]@{}
    $global:avisoBkp = $null
    if (-not (Test-Path $arqBkp)) { return }
    foreach ($arq in @($arqBkp, "$arqBkp.anterior")) {
        if (-not (Test-Path $arq)) { continue }
        try {
            $j = [IO.File]::ReadAllText($arq) | ConvertFrom-Json -ErrorAction Stop
            foreach ($p in $j.PSObject.Properties) { $global:Bkp[$p.Name] = $p.Value }
            if ($arq -ne $arqBkp) { $global:avisoBkp = 'O backup principal estava estragado, usei a cópia anterior. Confira o que está aplicado antes de restaurar.' }
            return
        } catch { $global:Bkp = [ordered]@{} }
    }
    # nenhum deu pra ler. separa o arquivo ruim em vez de sobrescrever
    Move-Item $arqBkp "$arqBkp.estragado-$(Get-Date -Format yyyyMMddHHmmss)" -Force -ErrorAction SilentlyContinue
    $global:avisoBkp = 'O arquivo de backup estava estragado e foi separado. Se restaurar agora, os ajustes voltam para o padrão do Windows.'
}
# grava num .tmp, confere se da pra ler e so depois troca. queda de luz no meio nao estraga o backup
function Salva-Backup {
    if ($Bkp.Count -eq 0) { Remove-Item $arqBkp -Force -ErrorAction SilentlyContinue; return }
    $json = $Bkp | ConvertTo-Json -Depth 6
    $tmp = "$arqBkp.tmp"
    [IO.File]::WriteAllText($tmp, $json, (New-Object Text.UTF8Encoding $false))
    $null = [IO.File]::ReadAllText($tmp) | ConvertFrom-Json -ErrorAction Stop
    if (Test-Path $arqBkp) { Copy-Item $arqBkp "$arqBkp.anterior" -Force -ErrorAction Stop }
    Move-Item $tmp $arqBkp -Force -ErrorAction Stop
}

# so limpa pasta que termina em \Temp ou ...Cache. se o TEMP estiver apontando
# pra um lugar estranho (C:\, pasta do usuario) nao apaga nada
function Pasta-Segura($p) {
    if (-not $p) { return $false }
    try { $full = [IO.Path]::GetFullPath($p).TrimEnd('\') } catch { return $false }
    if ($full.Length -lt 8) { return $false }
    $nunca = @($env:windir, "$env:windir\System32", $env:USERPROFILE, $env:ProgramData, $env:LOCALAPPDATA, $env:APPDATA,
               $env:ProgramFiles, ${env:ProgramFiles(x86)}, $env:SystemDrive) | Where-Object { $_ } | ForEach-Object { $_.TrimEnd('\') }
    if ($nunca -contains $full) { return $false }
    $full -match '\\(Temp|[^\\]*Cache)$'
}

# o Remove-Item -Recurse do PowerShell 5 entra dentro de junction e apaga o que esta
# do outro lado (pode ser qualquer pasta do PC). por isso: link apaga so o link, pasta vai pelo rd
function Limpa-Pastas($lista) {
    foreach ($p in $lista) {
        if (-not (Pasta-Segura $p) -or -not (Test-Path -LiteralPath $p)) { continue }
        foreach ($i in @(Get-ChildItem -LiteralPath $p -Force -ErrorAction SilentlyContinue)) {
            try {
                if ($i.Attributes -band [IO.FileAttributes]::ReparsePoint) {
                    if ($i.PSIsContainer) { [IO.Directory]::Delete($i.FullName, $false) } else { [IO.File]::Delete($i.FullName) }
                } elseif ($i.PSIsContainer) {
                    & cmd.exe /c rd /s /q $i.FullName 2>$null | Out-Null
                } else {
                    Remove-Item -LiteralPath $i.FullName -Force -ErrorAction SilentlyContinue
                }
            } catch {}
        }
    }
}

#endregion


