# junta as partes de src/ num .bat so (dist/Windows_Debloat.bat) e gera o .zip
# uso:  .\build.ps1                         -> usa versao e repositorio do projeto.json
#       .\build.ps1 -Exe                    -> tambem gera o "Windows Debloat.exe" (so no Windows)
#       .\build.ps1 -Versao 4.3 -Repo usuario/windows-debloat
# roda no Windows PowerShell 5 e no PowerShell 7 (Windows, Linux, GitHub Actions)
# quem nao quer abrir o PowerShell pode so dar dois cliques no compilar.bat

param([string]$Versao, [string]$Repo, [switch]$Exe)
$ErrorActionPreference = 'Stop'

$raiz = $PSScriptRoot
$cfg  = [IO.File]::ReadAllText((Join-Path $raiz 'projeto.json')) | ConvertFrom-Json
if (-not $Versao) { $Versao = "$($cfg.versao)" }
$repo = $(if ($Repo) { $Repo } else { "$($cfg.repo)" }).Trim()

# com o repositorio preenchido, o programa avisa quando sair versao nova.
# o versao.txt vai junto de cada Release, entao "latest/download" sempre aponta pra mais nova
$urlVersao = ''
$urlBaixar = ''
if ($repo) {
    $urlVersao = "https://github.com/$repo/releases/latest/download/versao.txt"
    $urlBaixar = "https://github.com/$repo/releases/latest"
}

$src = Join-Path $raiz 'src'
$partes = Get-ChildItem $src | Where-Object { $_.Name -match '^\d\d-.+\.(bat|ps1)$' } | Sort-Object Name
if (-not $partes) { throw 'nao achei os arquivos em src/' }

# tudo com \n por dentro, vira \r\n so no final (o .bat precisa de CRLF)
$txt  = ($partes | ForEach-Object { [IO.File]::ReadAllText($_.FullName) -replace "`r`n", "`n" }) -join ''
$xaml = ([IO.File]::ReadAllText((Join-Path $src 'tela.xaml')) -replace "`r`n", "`n").TrimEnd("`n")
$b64  = [Convert]::ToBase64String([IO.File]::ReadAllBytes((Join-Path $src 'icone.ico')))
$ico  = ($b64 -split '(.{120})' | Where-Object { $_ }) -join "`n"

foreach ($marca in '{{XAML}}', '{{ICONE}}', '{{VERSAO}}', '{{URL_VERSAO}}') {
    $n = ([regex]::Matches($txt, [regex]::Escape($marca))).Count
    if ($n -ne 1) { throw "a marca $marca aparece $n vezes em src/, era pra ser 1" }
}
$txt = $txt.Replace('{{XAML}}', $xaml).Replace('{{ICONE}}', $ico).Replace('{{VERSAO}}', $Versao).Replace('{{URL_VERSAO}}', $urlVersao)

$dist = Join-Path $raiz 'dist'
if (-not (Test-Path $dist)) { New-Item $dist -ItemType Directory | Out-Null }
$saida = Join-Path $dist 'Windows_Debloat.bat'
# UTF-8 SEM BOM: com BOM o cmd nao entende a primeira linha do .bat
[IO.File]::WriteAllText($saida, ($txt -replace "`n", "`r`n"), (New-Object Text.UTF8Encoding $false))

$zip = Join-Path $dist 'Windows_Debloat.zip'
if (Test-Path $zip) { Remove-Item $zip -Force }
Compress-Archive -Path $saida -DestinationPath $zip

# arquivo que o programa consulta pra saber se tem versao nova (sobe junto na Release)
if ($urlBaixar) {
    [IO.File]::WriteAllText((Join-Path $dist 'versao.txt'), "$Versao|$urlBaixar`n", (New-Object Text.UTF8Encoding $false))
}
"pronto: $saida  (v$Versao)"

if ($Exe) {
    if ($env:OS -ne 'Windows_NT') { throw 'o .exe so da pra gerar no Windows' }

    # o .exe roda so a parte em PowerShell (tudo depois do primeiro #>)
    $ps1 = Join-Path $dist 'WindowsDebloat.ps1'
    $icoArq = Join-Path $dist 'icone.ico'
    [IO.File]::WriteAllText($ps1, ($txt.Substring($txt.IndexOf("`n#>") + 3) -replace "`n", "`r`n"), (New-Object Text.UTF8Encoding $true))
    Copy-Item (Join-Path $src 'icone.ico') $icoArq -Force

    if (-not (Get-Module -ListAvailable ps2exe)) {
        "baixando o PS2EXE (modulo gratuito do PowerShell Gallery)..."
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        if (-not (Get-PackageProvider -ListAvailable -Name NuGet -ErrorAction SilentlyContinue)) {
            Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Scope CurrentUser -Force | Out-Null
        }
        Install-Module ps2exe -Scope CurrentUser -Force -AllowClobber
    }
    Import-Module ps2exe

    # versao do arquivo precisa ter 4 numeros (4.2 -> 4.2.0.0)
    $v4 = ((@($Versao.Split('.')) + @('0', '0', '0', '0'))[0..3]) -join '.'
    $exeArq = Join-Path $dist 'Windows Debloat.exe'
    Invoke-ps2exe -inputFile $ps1 -outputFile $exeArq -iconFile $icoArq -noConsole -STA -requireAdmin `
        -title 'Windows Debloat' -product 'Windows Debloat' -description 'Otimizador do Windows para jogos' -version $v4 | Out-Null
    Remove-Item $ps1, $icoArq -Force -ErrorAction SilentlyContinue
    if (-not (Test-Path $exeArq)) { throw 'o .exe nao foi criado' }
    "pronto: $exeArq"
}
