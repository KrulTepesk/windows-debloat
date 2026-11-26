
# Windows Debloat
# feito pra Windows 10/11. salva tudo que mexe em C:\ProgramData\WindowsDebloat

$versao = '{{VERSAO}}'

# link de um .txt com a versao mais nova, no formato:  3.2|https://link-pra-baixar
# deixa vazio se nao quiser checar atualizacao
$urlVersao = '{{URL_VERSAO}}'

$ErrorActionPreference = 'Continue'

# arquivo baixado da internet vem com a marca "Mark of the Web" e o Windows pergunta
# "fornecedor desconhecido" toda vez que abre. tira a marca pra so perguntar na primeira vez
if ($env:SELF) { try { Unblock-File -LiteralPath $env:SELF -ErrorAction Stop } catch {} }

# tem que ser o enum. IsInRole('Administrator') com texto procura um grupo com esse nome,
# nunca acha, e o programa ficava se reabrindo sem parar
$adm = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $adm) {
    # trava contra loop: se ja e a copia reaberta como admin e mesmo assim nao e admin, para aqui
    if ($env:DEBLOAT_ELEVADO -eq 'elevado') {
        Add-Type -AssemblyName PresentationFramework
        [Windows.MessageBox]::Show('Não consegui abrir como administrador. Clique com o botão direito no arquivo e escolha "Executar como administrador".', 'Windows Debloat') | Out-Null
        exit
    }
    # rodando pelo .bat reabre o .bat, rodando como .exe reabre o proprio exe (o .exe ja pede admin sozinho)
    try {
        if ($env:SELF) { Start-Process -FilePath $env:SELF -ArgumentList 'elevado' -Verb RunAs }
        else { Start-Process -FilePath ([Diagnostics.Process]::GetCurrentProcess().MainModule.FileName) -Verb RunAs }
    } catch {}
    exit
}

Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

if ([Environment]::OSVersion.Version.Major -lt 10) {
    [Windows.MessageBox]::Show('Esse programa é só para Windows 10 e 11.', 'Windows Debloat') | Out-Null
    exit
}

# so deixa abrir um por vez, senao os dois brigam pelo mesmo backup
$global:trava = New-Object Threading.Mutex($false, 'Global\WindowsDebloat')
$livre = $false
try { $livre = $trava.WaitOne(0) } catch [Threading.AbandonedMutexException] { $livre = $true }
if (-not $livre) {
    [Windows.MessageBox]::Show('O Windows Debloat já está aberto em outra janela.', 'Windows Debloat') | Out-Null
    exit
}

$pasta   = "$env:ProgramData\WindowsDebloat"
# quem usou as versoes antigas (Otimizador Gamer, Windows Debloat) tem o backup na pasta velha. traz pra ca
foreach ($velha in "$env:ProgramData\KrulWinDebloat", "$env:ProgramData\OtimizadorGamer") {
    if ((Test-Path $velha) -and -not (Test-Path $pasta)) { try { Move-Item $velha $pasta -Force -ErrorAction Stop } catch {} }
}
$arqBkp  = "$pasta\backup.json"
$arqLog  = "$pasta\log.txt"
$arqPlano = "$pasta\plano.txt"
$rxGuid  = '([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12})'
if (-not (Test-Path $pasta)) { New-Item $pasta -ItemType Directory -Force | Out-Null }
# log passou de 1 MB, guarda o antigo e comeca outro
if ((Test-Path $arqLog) -and (Get-Item $arqLog).Length -gt 1MB) { Move-Item $arqLog "$arqLog.antigo" -Force -ErrorAction SilentlyContinue }
$global:ocupado = $false


