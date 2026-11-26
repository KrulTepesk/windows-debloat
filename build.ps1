# junta as partes de src/ num .bat so (dist/Windows_Debloat.bat) e gera o .zip
# uso:  .\build.ps1                         -> usa versao e repositorio do projeto.json
#       .\build.ps1 -Versao 4.2 -Repo usuario/windows-debloat
# roda no Windows PowerShell 5 e no PowerShell 7 (Windows, Linux, GitHub Actions)

param([string]$Versao, [string]$Repo)
$ErrorActionPreference = 'Stop'

$raiz = $PSScriptRoot
$cfg  = [IO.File]::ReadAllText((Join-Path $raiz 'projeto.json')) | ConvertFrom-Json
if (-not $Versao) { $Versao = "$($cfg.versao)" }
$repo = $(if ($Repo) { $Repo } else { "$($cfg.repo)" }).Trim()

# com o repositorio preenchido, o programa avisa quando sair versao nova
$urlVersao = ''
$urlBaixar = ''
if ($repo) {
    $urlVersao = "https://raw.githubusercontent.com/$repo/main/versao.txt"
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

# arquivo que o programa consulta pra saber se tem versao nova
if ($urlBaixar) {
    [IO.File]::WriteAllText((Join-Path $raiz 'versao.txt'), "$Versao|$urlBaixar`n", (New-Object Text.UTF8Encoding $false))
}

"pronto: $saida  (v$Versao)"
