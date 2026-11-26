#region criar .exe
# usa o PS2EXE (modulo gratis do PowerShell Gallery). o icone vai embutido aqui embaixo em base64

$icoB64 = @'
{{ICONE}}
'@ -replace '\s', ''

function Cria-Exe {
    if ($global:ocupado) { return }
    if (-not (Pergunta "Vou baixar o PS2EXE (gratuito, do PowerShell Gallery) e criar o 'Windows Debloat.exe' na sua Área de Trabalho.`n`nAlguns antivírus estranham .exe feito assim, sem assinatura digital. É falso positivo, mas pode acontecer.`n`nContinuar?")) { return }
    Ocupado $true
    $build = "$pasta\build"
    if (-not (Test-Path $build)) { New-Item $build -ItemType Directory -Force | Out-Null }

    # pega so a parte powershell deste arquivo (tudo depois do primeiro #>)
    $src = [IO.File]::ReadAllText($env:SELF, [Text.Encoding]::UTF8)
    $i = $src.IndexOf("`n#>")
    [IO.File]::WriteAllText("$build\WindowsDebloat.ps1", $src.Substring($i + 3), (New-Object Text.UTF8Encoding $true))
    [IO.File]::WriteAllBytes("$build\icone.ico", [Convert]::FromBase64String($icoB64))
    $saida = Join-Path ([Environment]::GetFolderPath('Desktop')) 'Windows Debloat.exe'

    Log 'baixando o PS2EXE e compilando, pode levar um minuto...'
    $j = Start-Job -ArgumentList $build, $saida, $versao -ScriptBlock {
        param($b, $out, $v)
        try {
            [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
            if (-not (Get-Module -ListAvailable ps2exe)) {
                if (-not (Get-PackageProvider -ListAvailable -Name NuGet -ErrorAction SilentlyContinue)) {
                    Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Scope CurrentUser -Force | Out-Null
                }
                Install-Module ps2exe -Scope CurrentUser -Force -AllowClobber -ErrorAction Stop
            }
            Import-Module ps2exe -ErrorAction Stop
            Invoke-ps2exe -inputFile "$b\WindowsDebloat.ps1" -outputFile $out -iconFile "$b\icone.ico" -noConsole -STA -requireAdmin `
                -title 'Windows Debloat' -product 'Windows Debloat' -description 'Otimizador do Windows para jogos' -version (((@($v.Split('.')) + @('0', '0', '0', '0'))[0..3]) -join '.') | Out-Null
            if (Test-Path $out) { 'ok' } else { 'o .exe não foi criado' }
        } catch { $_.Exception.Message }
    }
    while ($j.State -eq 'Running') { Bombeia; Start-Sleep -Milliseconds 40 }
    $r = @(Receive-Job $j) | Select-Object -Last 1
    Remove-Job $j -Force
    Ocupado $false
    if ($r -eq 'ok') {
        Log "exe criado: $saida"
        Start-Process explorer.exe "/select,`"$saida`""
    } else { Log "não deu pra criar o exe: $r" }
}

# rodando como .exe nao tem o que compilar
if ($env:SELF) { $LnkExe.Add_MouseLeftButtonUp({ Cria-Exe }) } else { $LnkExe.Visibility = 'Collapsed' }

try {
    $ms = New-Object IO.MemoryStream (, [Convert]::FromBase64String($icoB64))
    $win.Icon = [Windows.Media.Imaging.BitmapFrame]::Create($ms)
} catch {}

#endregion


