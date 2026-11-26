#region otimizacoes
# Grp: sys, cpu, gpu, net, clean, adv
# Fab: so aparece pra esse fabricante (vazio = todos)
# So:  'notebook' ou 'desktop' (vazio = os dois)
# Pf:  perfil. 'e' entra no Equilibrado e no Competitivo, 'c' so no Competitivo

$MMP   = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile'
$GAMES = "$MMP\Tasks\Games"
$TCP   = 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces'
$CDM   = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'
$DGRD  = 'HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard'
$CTX   = 'HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}'
$VIDEO = 'HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}'
$SUBCPU = '54533251-82be-4824-96c1-47b60b740d00'

$tweaks = @(

  # ---------- windows ----------
  @{ Id='energia'; Grp='sys'; So='desktop'; Pf='e'; Mais='Ativa o plano Desempenho Máximo, tira a suspensão do USB, a economia do PCIe e desliga a hibernação'; Title='Plano de energia Desempenho Máximo'; On=$true; BKeys=@('pwr.plano')
     Desc='Deixa os clocks altos e tira a economia de energia do USB e do PCIe'
     Skip={ if ($global:cpu -eq 'amd' -and $x3dDuplo) { 'Seu X3D tem dois CCDs e funciona melhor no plano Equilibrado. Melhor não mexer.' } }
     Pre={
        if (-not $Bkp.Contains('pwr.plano')) { if ("$(powercfg /getactivescheme)" -match $rxGuid) { $Bkp['pwr.plano'] = $matches[1] } }
        if (-not $Bkp.Contains('pwr.hiber')) {
            $h = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Power' -ErrorAction SilentlyContinue).HibernateEnabled
            $Bkp['pwr.hiber'] = $(if ($null -eq $h) { 1 } else { [int]$h })
        } }
     Do={
        # se nao conseguir o plano, para aqui. antes ele mexia no USB/PCIe do SEU plano sem backup
        $g = Plano-Max
        if (-not $g) { throw 'este Windows não deixou criar o plano Desempenho Máximo. Nada foi mudado' }
        Ativa-Plano $g
        if ((Plano-Atual) -ne $g) { throw 'não consegui ativar o plano Desempenho Máximo' }
        try { Set-Pwr 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0 $g } catch {}   # usb
        try { Set-Pwr 501a4d13-42af-4429-9fd1-a8218c268e20 ee12f906-d277-404b-b6da-e5fa1a576df5 0 $g } catch {}   # pcie
        powercfg -h off | Out-Null }
     Undo={
        $voltou = $false
        if ($Bkp.Contains('pwr.plano')) {
            $orig = $Bkp['pwr.plano']
            if (Plano-Existe $orig) { Ativa-Plano $orig; $voltou = ((Plano-Atual) -eq "$orig".ToLower()) }
            $Bkp.Remove('pwr.plano')
        }
        if (-not $voltou) { Ativa-Plano SCHEME_BALANCED }
        $h = 1
        if ($Bkp.Contains('pwr.hiber')) { $h = [int]$Bkp['pwr.hiber']; $Bkp.Remove('pwr.hiber') }
        if ($h -eq 1) { powercfg -h on | Out-Null } else { powercfg -h off | Out-Null } }
     Test={ $a = Plano-Atual; $g = $(if (Test-Path $arqPlano) { "$(Get-Content $arqPlano -Raw)".Trim().ToLower() }); ($g -and $a -eq $g) -or ("$(powercfg /getactivescheme)" -match 'Ultimate|Desempenho M') } }

  @{ Id='modonote'; Grp='sys'; So='notebook'; Pf='e'; Title='Melhor desempenho na tomada'; On=$true
     Desc='No carregador o notebook usa o modo Melhor desempenho. Na bateria continua economizando'
     Items={ regv 'HKLM:\SYSTEM\CurrentControlSet\Control\Power\User\PowerSchemes' 'ActiveOverlayAcPowerScheme' String 'ded574b5-45a0-4f42-8737-46345c09c238' $null } }

  @{ Id='gamemode'; Grp='sys'; Pf='e'; Title='Modo de Jogo'; On=$true
     Desc='O Windows segura atualizações e tarefas pesadas enquanto você joga'
     Items={
        regv 'HKCU:\Software\Microsoft\GameBar' 'AutoGameModeEnabled' DWord 1 $null
        regv 'HKCU:\Software\Microsoft\GameBar' 'AllowAutoGameMode' DWord 1 $null } }

  @{ Id='dvr'; Grp='sys'; Pf='e'; Title='Desligar gravação do Xbox Game Bar'; On=$true
     Desc='A captura em segundo plano fica gravando o tempo todo e come FPS'
     Items={
        regv 'HKCU:\System\GameConfigStore' 'GameDVR_Enabled' DWord 0 1
        regv 'HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR' 'AppCaptureEnabled' DWord 0 1
        regv 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\GameDVR' 'AllowGameDVR' DWord 0 $null } }

  @{ Id='prioridade'; Grp='sys'; Pf='e'; Title='Prioridade alta para jogos'; On=$true
     Desc='O agendador do Windows dá mais CPU e GPU pro jogo que está aberto'
     Items={
        regv $MMP   'SystemResponsiveness' DWord 10 20
        regv $GAMES 'GPU Priority' DWord 8 8
        regv $GAMES 'Priority' DWord 6 2
        regv $GAMES 'Scheduling Category' String 'High' 'Medium'
        regv $GAMES 'SFIO Priority' String 'High' 'Normal' } }

  @{ Id='throttle'; Grp='sys'; Pf='c'; Title='Desligar Power Throttling'; On=$true
     Desc=$(if ($notebook) { 'Impede o Windows de segurar a CPU de programas em segundo plano. No notebook gasta mais bateria' } else { 'Impede o Windows de segurar a CPU de programas em segundo plano (Discord, OBS)' })
     Items={ regv 'HKLM:\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling' 'PowerThrottlingOff' DWord 1 $null } }

  @{ Id='mouse'; Grp='sys'; Pf='c'; Title='Tirar aceleração do mouse'; On=$true
     Desc='Movimento 1:1, a mira fica igual não importa a velocidade da mão'
     Items={
        regv 'HKCU:\Control Panel\Mouse' 'MouseSpeed' String '0' '1'
        regv 'HKCU:\Control Panel\Mouse' 'MouseThreshold1' String '0' '6'
        regv 'HKCU:\Control Panel\Mouse' 'MouseThreshold2' String '0' '10' } }

  @{ Id='visual'; Grp='sys'; Pf='c'; Title='Desligar transparência e animações'; On=$false
     Desc='Deixa o Windows mais leve. Fica um pouco mais feio'
     Items={
        regv 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' 'EnableTransparency' DWord 0 1
        regv 'HKCU:\Control Panel\Desktop\WindowMetrics' 'MinAnimate' String '0' '1' } }

  @{ Id='bgapps'; Grp='sys'; Pf='c'; Title='Bloquear apps da Store em segundo plano'; On=$true
     Desc='Sobra memória e CPU, mas WhatsApp, Teams e outros apps da Store param de avisar quando estão fechados'
     Items={ regv 'HKCU:\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications' 'GlobalUserDisabled' DWord 1 0 } }

  @{ Id='telemetria'; Grp='sys'; Pf='e'; Mais='Serviço DiagTrack desativado'; Title='Menos telemetria e sugestões'; On=$true; BKeys=@('svc.DiagTrack')
     Desc='Desliga o serviço DiagTrack e os apps que o Windows instala sozinho'
     Items={
        regv 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection' 'AllowTelemetry' DWord 0 $null
        regv $CDM 'SystemPaneSuggestionsEnabled' DWord 0 1
        regv $CDM 'SilentInstalledAppsEnabled' DWord 0 1 }
     Pre={
        $s = Get-Service DiagTrack -ErrorAction SilentlyContinue
        if ($s -and -not $Bkp.Contains('svc.DiagTrack')) { $Bkp['svc.DiagTrack'] = $s.StartType.ToString() } }
     Do={
        Set-Service DiagTrack -StartupType Disabled -ErrorAction SilentlyContinue
        Stop-Service DiagTrack -Force -ErrorAction SilentlyContinue }
     Undo={
        $st = 'Automatic'
        if ($Bkp.Contains('svc.DiagTrack')) { $st = $Bkp['svc.DiagTrack']; $Bkp.Remove('svc.DiagTrack') }
        Set-Service DiagTrack -StartupType $st -ErrorAction SilentlyContinue
        if ($st -eq 'Automatic') { Start-Service DiagTrack -ErrorAction SilentlyContinue } }
     Test={ $s = Get-Service DiagTrack -ErrorAction SilentlyContinue; (-not $s) -or ($s.StartType -eq 'Disabled') } }

  @{ Id='aderencia'; Grp='sys'; Pf='e'; Title='Desligar o atalho das Teclas de Aderência'; On=$true
     Desc='Apertar Shift 5 vezes no meio do jogo não abre mais aquela janela que te tira da partida'
     Items={
        regv 'HKCU:\Control Panel\Accessibility\StickyKeys' 'Flags' String '506' '510'
        regv 'HKCU:\Control Panel\Accessibility\ToggleKeys' 'Flags' String '58' '62'
        regv 'HKCU:\Control Panel\Accessibility\Keyboard Response' 'Flags' String '122' '126' } }

  @{ Id='driverwu'; Grp='sys'; Pf='e'; Title='Windows Update não troca seus drivers'; On=$true
     Desc='Impede o Windows de "atualizar" o driver de vídeo pra uma versão velha. Driver de outras peças também passa a ser atualizado só por você'
     Items={
        regv 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate' 'ExcludeWUDriversInQualityUpdate' DWord 1 $null
        regv 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\DriverSearching' 'SearchOrderConfig' DWord 0 1 } }

  @{ Id='reiniciowu'; Grp='sys'; Pf='e'; Title='Windows Update não reinicia o PC sozinho'; On=$true
     Desc='Com alguém usando o PC, a atualização espera você reiniciar. Nada de reiniciar no meio da partida'
     Items={ regv 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU' 'NoAutoRebootWithLoggedOnUsers' DWord 1 $null } }

  # ---------- coisas inuteis do windows ----------
  # tudo por registro/politica, entao tem backup e volta igual o resto
  @{ Id='copilot'; Grp='bloat'; Pf='e'; Title='Desligar o Copilot'; On=$true
     Desc='Tira o Copilot da barra de tarefas e impede ele de rodar'
     Items={
        regv 'HKCU:\Software\Policies\Microsoft\Windows\WindowsCopilot' 'TurnOffWindowsCopilot' DWord 1 $null
        regv 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot' 'TurnOffWindowsCopilot' DWord 1 $null
        regv 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'ShowCopilotButton' DWord 0 $null } }

  @{ Id='widgets'; Grp='bloat'; Pf='e'; Title='Desligar Widgets'; On=$true
     Desc='O painel de notícias e clima fica rodando em segundo plano e gastando memória'
     Items={ regv 'HKLM:\SOFTWARE\Policies\Microsoft\Dsh' 'AllowNewsAndInterests' DWord 0 $null } }

  @{ Id='recall'; Grp='bloat'; Pf='e'; Title='Desligar o Recall'; On=$true
     Desc='O Windows para de tirar print da tela a cada poucos segundos. Só existe em PCs Copilot+'
     Items={
        regv 'HKCU:\Software\Policies\Microsoft\Windows\WindowsAI' 'DisableAIDataAnalysis' DWord 1 $null
        regv 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI' 'DisableAIDataAnalysis' DWord 1 $null } }

  @{ Id='bing'; Grp='bloat'; Pf='e'; Title='Tirar o Bing da pesquisa do Iniciar'; On=$true
     Desc='A pesquisa procura só no seu PC, mais rápida e sem mandar o que você digita pra internet'
     Items={
        regv 'HKCU:\Software\Policies\Microsoft\Windows\Explorer' 'DisableSearchBoxSuggestions' DWord 1 $null
        regv 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Search' 'BingSearchEnabled' DWord 0 $null
        regv 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search' 'AllowCortana' DWord 0 $null } }

  @{ Id='anuncios'; Grp='bloat'; Pf='e'; Title='Tirar anúncios e sugestões'; On=$true
     Desc='Some a propaganda do Iniciar, das Configurações, do Explorer e da tela de bloqueio'
     Items={
        regv $CDM 'SubscribedContent-338388Enabled' DWord 0 $null
        regv $CDM 'SubscribedContent-338389Enabled' DWord 0 $null
        regv $CDM 'SubscribedContent-338393Enabled' DWord 0 $null
        regv $CDM 'SubscribedContent-353694Enabled' DWord 0 $null
        regv $CDM 'SubscribedContent-353696Enabled' DWord 0 $null
        regv $CDM 'SoftLandingEnabled' DWord 0 $null
        regv $CDM 'RotatingLockScreenOverlayEnabled' DWord 0 $null
        regv 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'Start_IrisRecommendations' DWord 0 $null
        regv 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'ShowSyncProviderNotifications' DWord 0 $null
        regv 'HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo' 'Enabled' DWord 0 $null } }

  @{ Id='edge'; Grp='bloat'; Pf='c'; Title='Edge não fica aberto escondido'; On=$true
     Desc='O Edge para de rodar em segundo plano depois de fechado. Ele vai mostrar "gerenciado pela organização", é normal'
     Items={
        regv 'HKLM:\SOFTWARE\Policies\Microsoft\Edge' 'StartupBoostEnabled' DWord 0 $null
        regv 'HKLM:\SOFTWARE\Policies\Microsoft\Edge' 'BackgroundModeEnabled' DWord 0 $null } }

  @{ Id='entrega'; Grp='bloat'; Pf='e'; Title='Não enviar atualizações pra outros PCs'; On=$true
     Desc='Por padrão o Windows usa sua internet pra mandar atualização pra PCs de estranhos. Isso desliga'
     Items={ regv 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization' 'DODownloadMode' DWord 0 $null } }

  @{ Id='ceip'; Grp='bloat'; Pf='c'; Mais='Tarefas agendadas desativadas: Microsoft Compatibility Appraiser, ProgramDataUpdater, Consolidator e UsbCeip'; Title='Desligar tarefas de coleta de dados'; On=$true; BKeys=@('ceip|*')
     Desc='O Compatibility Appraiser e companhia, que às vezes comem CPU do nada'
     Skip={ if (-not (Tarefas-Ceip)) { 'Seu Windows não tem essas tarefas.' } }
     Pre={ foreach ($x in Tarefas-Ceip) { $k = "ceip|$($x.TaskPath)$($x.TaskName)"; if (-not $Bkp.Contains($k)) { $Bkp[$k] = [string]$x.State } } }
     Do={ Tarefas-Ceip | Disable-ScheduledTask -ErrorAction SilentlyContinue | Out-Null }
     Undo={
        foreach ($k in @($Bkp.Keys | Where-Object { $_ -like 'ceip|*' })) {
            $full = $k.Substring(5); $i = $full.LastIndexOf('\')
            if ($Bkp[$k] -ne 'Disabled') { Enable-ScheduledTask -TaskPath $full.Substring(0, $i + 1) -TaskName $full.Substring($i + 1) -ErrorAction SilentlyContinue | Out-Null }
            $Bkp.Remove($k)
        } }
     Test={ @(Tarefas-Ceip | Where-Object { $_.State -ne 'Disabled' }).Count -eq 0 } }

  # ---------- windows mais pratico ----------
  @{ Id='finalizar'; Grp='pratico'; Pf='e'; Title='"Finalizar tarefa" no botão direito da barra de tarefas'; On=$true
     Desc='Fecha jogo ou programa travado direto pela barra de tarefas, sem abrir o Gerenciador de Tarefas'
     Skip={ if ([Environment]::OSVersion.Version.Build -lt 22631) { 'Precisa do Windows 11 23H2 ou mais novo.' } }
     Items={ regv 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\TaskbarDeveloperSettings' 'TaskbarEndTask' DWord 1 $null } }

  @{ Id='extensoes'; Grp='pratico'; Pf='e'; Title='Mostrar a extensão dos arquivos'; On=$true
     Desc='Mostra o .exe, .bat, .pdf no nome. Ajuda a não cair em vírus disfarçado de foto ou documento'
     Items={ regv 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'HideFileExt' DWord 0 1 } }

  # a chave so existe por causa desse ajuste, entao desfazer = apagar ela (se nao existia antes)
  @{ Id='menuclassico'; Grp='pratico'; Title='Menu de clique direito clássico'; On=$false; BKeys=@('ctx.existia')
     Desc='Volta o menu completo do botão direito, sem precisar clicar em "Mostrar mais opções". Aparece depois de reiniciar'
     Mais='Cria a chave HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32 com valor vazio'
     Skip={ if ([Environment]::OSVersion.Version.Build -lt 22000) { 'Só existe no Windows 11.' } }
     Pre={ if (-not $Bkp.Contains('ctx.existia')) { $Bkp['ctx.existia'] = [bool](Test-Path -LiteralPath $CTX) } }
     Do={
        $k = "$CTX\InprocServer32"
        if (-not (Test-Path -LiteralPath $k)) { New-Item -Path $k -Force -ErrorAction Stop | Out-Null }
        Set-Item -LiteralPath $k -Value '' -ErrorAction Stop }
     Undo={
        $existia = $false
        if ($Bkp.Contains('ctx.existia')) { $existia = [bool]$Bkp['ctx.existia']; $Bkp.Remove('ctx.existia') }
        if (-not $existia) { Remove-Item -LiteralPath $CTX -Recurse -Force -ErrorAction SilentlyContinue } }
     Test={ Test-Path -LiteralPath "$CTX\InprocServer32" } }

  # ---------- processador ----------
  @{ Id='parking'; Grp='cpu'; Pf='c'; Title='Desligar Core Parking'; On=$true
     Desc='Mantém todos os núcleos acordados, evita engasgo quando o jogo pede mais thread'
     Skip={
        if ($global:cpu -eq 'amd' -and $x3dDuplo) { return 'Pulado: no seu X3D o driver da AMD usa o Core Parking para mandar o jogo pro CCD com V-Cache.' }
        if ($null -eq (Get-Pwr $SUBCPU 0cc5b647-c1df-4637-891a-dec35c318583)) { 'Seu Windows não tem essa opção.' } }
     Items={ pwrv $SUBCPU 0cc5b647-c1df-4637-891a-dec35c318583 100 } }

  @{ Id='boost'; Grp='cpu'; Pf='e'; Title='Turbo agressivo'; On=$true
     Desc='O processador sobe o clock mais rápido quando o jogo precisa'
     Skip={ if ($null -eq (Get-Pwr $SUBCPU be337238-0d82-4146-a960-4f3749d470c7)) { 'Seu Windows não tem essa opção.' } }
     Items={ pwrv $SUBCPU be337238-0d82-4146-a960-4f3749d470c7 2 } }

  @{ Id='epp'; Grp='cpu'; Pf='e'; Fab='intel'; Title='Speed Shift no máximo (EPP 0)'; On=$true
     Desc='Diz pro processador Intel preferir desempenho em vez de economia'
     Skip={ if ($null -eq (Get-Pwr $SUBCPU 36687f9e-e3a5-4dbf-b1dc-15eb381c6863)) { 'Seu processador não tem Speed Shift.' } }
     Items={ pwrv $SUBCPU 36687f9e-e3a5-4dbf-b1dc-15eb381c6863 0 } }

  @{ Id='chipset'; Grp='cpu'; Fab='amd'; Title='Driver de chipset AMD'; Info={
        $c = Programas-Instalados | Where-Object { $_ -match 'AMD Chipset Software' } | Select-Object -First 1
        if ($c) { @{ Ok = $true; Text = 'Instalado' } }
        else { @{ Ok = $false; Text = 'Não encontrei. Baixe em amd.com/support, ele organiza os núcleos e o plano de energia do Ryzen.' } } } }

  @{ Id='microcode'; Grp='cpu'; Fab='intel'; Title='Microcode do processador'; Info={
        if ($null -eq $microcode) { return @{ Ok = $true; Text = 'Não consegui ler a versão. Mantenha a BIOS atualizada.' } }
        $hex = '0x{0:X}' -f $microcode
        if ($intel1314) {
            if ($microcode -ge 0x12B) { @{ Ok = $true; Text = "$hex, já tem a correção da Intel para 13ª/14ª geração." } }
            else { @{ Ok = $false; Text = "$hex. Na 13ª/14ª geração precisa ser 0x12B ou mais novo, senão o processador pode degradar. Atualize a BIOS." } }
        } else { @{ Ok = $true; Text = "$hex. Tudo certo, só mantenha a BIOS em dia." } } } }

  # ---------- placa de video ----------
  @{ Id='driver'; Grp='gpu'; Title='Driver da placa de vídeo'; Info={
        $p = Placa $global:gpu
        if (-not $p) { return @{ Ok = $false; Text = 'Não achei uma placa desse fabricante no PC.' } }
        $ver = $p.DriverVersion
        if ($global:gpu -eq 'nvidia') { $d = $ver -replace '\.', ''; if ($d.Length -ge 5) { $d = $d.Substring($d.Length - 5); $ver = $d.Substring(0, 3) + '.' + $d.Substring(3) } }
        $dias = $(if ($p.DriverDate) { [int]((Get-Date) - $p.DriverDate).TotalDays } else { 0 })
        if ($dias -gt 120) { @{ Ok = $false; Text = "$ver, de $([int]($dias/30)) meses atrás. Vale atualizar." } }
        else { @{ Ok = $true; Text = "$ver, recente." } } } }

  @{ Id='hags'; Grp='gpu'; Pf='e'; Title='Agendamento de GPU por hardware (HAGS)'; On=$true
     Desc='A placa organiza a própria fila de trabalho. Precisa para o Frame Generation da NVIDIA'
     Items={ regv 'HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers' 'HwSchMode' DWord 2 $null } }

  @{ Id='janela'; Grp='gpu'; Pf='e'; Title='Otimizações para jogos em janela'; On=$true
     Desc='Jogos em janela sem borda ganham a mesma latência da tela cheia'
     Items={
        $dx = 'HKCU:\Software\Microsoft\DirectX\UserGpuPreferences'
        $atual = (Get-ItemProperty $dx -ErrorAction SilentlyContinue).DirectXUserGlobalSettings
        regv $dx 'DirectXUserGlobalSettings' String (Junta-DX $atual 'SwapEffectUpgradeEnable' '1') (Junta-DX $atual 'SwapEffectUpgradeEnable' '0') } }

  # correcao, nao otimizacao. por isso fica fora dos perfis
  @{ Id='mpo'; Grp='gpu'; Title='Correção de piscadas (desligar MPO)'; On=$false
     Desc='Só ligue se tiver tela piscando ou travadinha com dois monitores ou overlay do Discord. Em algumas versões novas do Windows não tem efeito'
     Items={ regv 'HKLM:\SOFTWARE\Microsoft\Windows\Dwm' 'OverlayTestMode' DWord 5 $null } }

  @{ Id='nvtele'; Grp='gpu'; Pf='e'; Fab='nvidia'; Mais='Tarefas agendadas NvTm* desativadas'; Title='Desligar telemetria da NVIDIA'; On=$true; BKeys=@('task|*')
     Desc='Desativa as tarefas agendadas NvTm que ficam mandando dados'
     Skip={ if (-not (Tarefas-Nv)) { 'Seu driver não tem essas tarefas. Nada pra fazer aqui.' } }
     Pre={
        foreach ($x in @(Tarefas-Nv)) {
            $k = "task|$($x.TaskPath)$($x.TaskName)"
            if (-not $Bkp.Contains($k)) { $Bkp[$k] = [string]$x.State }
        } }
     Do={ Tarefas-Nv | Disable-ScheduledTask -ErrorAction SilentlyContinue | Out-Null }
     Undo={
        foreach ($k in @($Bkp.Keys | Where-Object { $_ -like 'task|*' })) {
            $full = $k.Substring(5); $i = $full.LastIndexOf('\')
            if ($Bkp[$k] -ne 'Disabled') { Enable-ScheduledTask -TaskPath $full.Substring(0, $i + 1) -TaskName $full.Substring($i + 1) -ErrorAction SilentlyContinue | Out-Null }
            $Bkp.Remove($k)
        } }
     Test={ @(Tarefas-Nv | Where-Object { $_.State -ne 'Disabled' }).Count -eq 0 } }

  @{ Id='nvcache'; Grp='gpu'; Fab='nvidia'; Title='Limpar cache de shader da NVIDIA'; On=$false; NoUndo=$true
     Desc='Use se algum jogo começou a travar depois de atualizar o driver. O primeiro carregamento fica mais lento'
     Do={ Limpa-Pastas @("$env:LOCALAPPDATA\NVIDIA\DXCache", "$env:LOCALAPPDATA\NVIDIA\GLCache", "$env:LOCALAPPDATA\NVIDIA Corporation\NV_Cache", "$env:ProgramData\NVIDIA Corporation\NV_Cache") } }

  @{ Id='ulps'; Grp='gpu'; Pf='c'; Fab='amd'; Title='Desligar ULPS'; On=$true
     Desc='O modo de economia extrema da Radeon às vezes causa tela preta e engasgo ao sair do descanso'
     Skip={ if (@(& { Get-ChildItem $VIDEO -ErrorAction SilentlyContinue | Where-Object { (Get-ItemProperty $_.PSPath -ErrorAction SilentlyContinue).ProviderName -match 'Advanced Micro|AMD|ATI' } }).Count -eq 0) { 'Não achei o driver da Radeon no registro.' } }
     Items={
        Get-ChildItem $VIDEO -ErrorAction SilentlyContinue |
            Where-Object { (Get-ItemProperty $_.PSPath -ErrorAction SilentlyContinue).ProviderName -match 'Advanced Micro|AMD|ATI' } |
            ForEach-Object { regv $_.PSPath 'EnableUlps' DWord 0 1 } } }

  @{ Id='amdcache'; Grp='gpu'; Fab='amd'; Title='Limpar cache de shader da AMD'; On=$false; NoUndo=$true
     Desc='Use se algum jogo começou a travar depois de atualizar o Adrenalin'
     Do={ Limpa-Pastas @("$env:LOCALAPPDATA\AMD\DxCache", "$env:LOCALAPPDATA\AMD\DxcCache", "$env:LOCALAPPDATA\AMD\VkCache", "$env:LOCALAPPDATA\AMD\GLCache") } }

  @{ Id='intcache'; Grp='gpu'; Fab='intel'; Title='Limpar cache de shader da Intel'; On=$false; NoUndo=$true
     Desc='Use se algum jogo começou a travar depois de atualizar o driver Arc'
     Do={ Limpa-Pastas @("$env:LOCALAPPDATA\Intel\ShaderCache", "$env:USERPROFILE\AppData\LocalLow\Intel\ShaderCache") } }

  # ---------- rede ----------
  # PnPCapabilities 24 = desmarca "permitir que o computador desligue este dispositivo pra economizar energia"
  @{ Id='nicenergia'; Grp='net'; Pf='e'; Title='Placa de rede sem economia de energia'; On=$true
     Desc=$(if ($notebook) { 'A placa de rede não "cochila" e evita pico de ping. No notebook gasta um pouco mais de bateria' } else { 'A placa de rede não "cochila" e evita pico de ping. Vale depois de reiniciar' })
     Skip={ if (-not (Chaves-Rede)) { 'Não achei placa de rede física.' } }
     Items={ foreach ($k in Chaves-Rede) { regv $k 'PnPCapabilities' DWord 24 $null } } }
  @{ Id='rede'; Grp='net'; Pf='e'; Title='Sem limite de rede durante jogo'; On=$true
     Desc='O Windows para de segurar os pacotes de rede quando tem áudio/vídeo tocando'
     Items={ regv $MMP 'NetworkThrottlingIndex' DWord -1 10 } }

  @{ Id='nagle'; Grp='net'; Pf='c'; Title='Desligar algoritmo de Nagle'; On=$true
     Desc='Pacotes pequenos saem na hora em vez de esperar juntar. Ajuda em jogo online'
     Items={
        Get-ChildItem $TCP -ErrorAction SilentlyContinue | ForEach-Object {
            regv $_.PSPath 'TcpAckFrequency' DWord 1 $null
            regv $_.PSPath 'TCPNoDelay' DWord 1 $null } } }

  # ---------- limpeza ----------
  @{ Id='temp'; Grp='clean'; Pf='e'; Mais='Apaga o conteúdo de %TEMP%, C:\Windows\Temp e D3DSCache. Não tem como desfazer, mas são só arquivos temporários'; Title='Limpar arquivos temporários'; On=$true; NoUndo=$true
     Desc='Pasta Temp do usuário e do Windows, cache do DirectX e DNS'
     Do={ Limpa-Pastas @($env:TEMP, "$env:windir\Temp", "$env:LOCALAPPDATA\D3DSCache"); ipconfig /flushdns | Out-Null } }

  # ---------- avancado ----------
  # NoFallback: se nao tiver backup, nao mexe. ligar a Integridade de Memoria a forca
  # com driver incompativel pode impedir o Windows de iniciar
  @{ Id='vbs'; Grp='adv'; Title='Desligar Integridade de Memória (VBS)'; On=$false; Warn=$true; NoFallback=$true
     Desc='Pode dar 5 a 10% de FPS, mas tira uma proteção contra vírus. Valorant e FACEIT podem pedir ela ligada'
     Skip={ if ((Get-ItemProperty "$DGRD\Scenarios\HypervisorEnforcedCodeIntegrity" -ErrorAction SilentlyContinue).Locked -eq 1) { 'Está travada pela BIOS/UEFI do seu PC. Não dá pra mudar por aqui.' } }
     Items={ regv "$DGRD\Scenarios\HypervisorEnforcedCodeIntegrity" 'Enabled' DWord 0 $null } }
)

# DirectXUserGlobalSettings guarda varias coisas juntas (AutoHDREnable=1;VRROptimizeEnable=0;...)
function Junta-DX($atual, $nome, $valor) {
    $p = [ordered]@{}
    foreach ($x in "$atual".Split(';')) { if ($x -match '^\s*([^=]+)=(.*)$') { $p[$matches[1].Trim()] = $matches[2].Trim() } }
    $p[$nome] = $valor
    (($p.Keys | ForEach-Object { "$_=$($p[$_])" }) -join ';') + ';'
}

$global:cacheTask = @{}
$global:cacheProgs = $null
function Limpa-Caches { Limpa-CachePwr; $global:cacheTask = @{}; $global:cacheProgs = $null; $global:cacheNic = $null }

# chaves de registro das placas de rede fisicas (wifi e cabo, sem VPN e virtuais)
$global:cacheNic = $null
function Chaves-Rede {
    if ($null -eq $global:cacheNic) {
        $guids = @(Get-NetAdapter -Physical -ErrorAction SilentlyContinue | ForEach-Object { "$($_.InterfaceGuid)".ToLower() })
        $global:cacheNic = @(Get-ChildItem 'HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e972-e325-11ce-bfc1-08002be10318}' -ErrorAction SilentlyContinue |
            Where-Object { $id = (Get-ItemProperty $_.PSPath -ErrorAction SilentlyContinue).NetCfgInstanceId; $id -and ($guids -contains "$id".ToLower()) } |
            ForEach-Object { $_.PSPath })
    }
    $global:cacheNic
}

function Tarefas-Nv {
    if (-not $cacheTask.ContainsKey('nv')) { $cacheTask['nv'] = @(Get-ScheduledTask -TaskName 'NvTm*' -ErrorAction SilentlyContinue) }
    $cacheTask['nv']
}
function Tarefas-Pasta($path) {
    if (-not $cacheTask.ContainsKey($path)) { $cacheTask[$path] = @(Get-ScheduledTask -TaskPath $path -ErrorAction SilentlyContinue) }
    $cacheTask[$path]
}

function Tarefas-Ceip {
    $lista = @(
        '\Microsoft\Windows\Application Experience\', 'Microsoft Compatibility Appraiser'
        '\Microsoft\Windows\Application Experience\', 'ProgramDataUpdater'
        '\Microsoft\Windows\Customer Experience Improvement Program\', 'Consolidator'
        '\Microsoft\Windows\Customer Experience Improvement Program\', 'UsbCeip'
    )
    for ($i = 0; $i -lt $lista.Count; $i += 2) { $n = $lista[$i + 1]; Tarefas-Pasta $lista[$i] | Where-Object { $_.TaskName -eq $n } }
}

function Itens($t) { if ($t.Items) { return @(& $t.Items) }; @() }

function Visivel($t) {
    if ($t.So -eq 'notebook' -and -not $notebook) { return $false }
    if ($t.So -eq 'desktop' -and $notebook) { return $false }
    if (-not $t.Fab) { return $true }
    if ($t.Grp -eq 'cpu') { return $t.Fab -eq $global:cpu }
    if ($t.Grp -eq 'gpu') { return $t.Fab -eq $global:gpu }
    $true
}

function Tem-Backup($t) {
    foreach ($e in Itens $t) {
        if ($e.K -eq 'pwr') { if ((chaves-pwr $e).Count) { return $true }; continue }
        if ($Bkp.Contains((chave $e))) { return $true }
    }
    foreach ($p in @($t.BKeys)) { if ($p -and @(@($Bkp.Keys) -like $p).Count) { return $true } }
    $false
}

function Aplica($t) {
    $lista = Itens $t
    foreach ($e in $lista) { $k = chave $e; if (-not $Bkp.Contains($k)) { $Bkp[$k] = ler $e } }
    if ($t.Pre) { & $t.Pre }
    Salva-Backup        # salva ANTES de mexer, se der pau no meio o backup ja ta la
    foreach ($e in $lista) { gravar $e }
    if ($t.Do) { & $t.Do }
}

# devolve 'ok', 'padrao' (sem backup, usou o padrao do windows) ou 'pulado' (sem backup e nao era seguro mexer)
# a chave do backup so sai DEPOIS que o valor voltou, se der erro ela fica la pra tentar de novo
function Desfaz($t) {
    $res = 'ok'; $erros = @()
    foreach ($e in Itens $t) {
        try {
            if ($e.K -eq 'pwr') {
                $ks = chaves-pwr $e
                if (-not $ks.Count) { $res = 'padrao'; continue }
                foreach ($k in $ks) { voltar $e $Bkp[$k]; $Bkp.Remove($k) }
                continue
            }
            $k = chave $e
            if ($Bkp.Contains($k)) { voltar $e $Bkp[$k]; $Bkp.Remove($k) }
            elseif ($t.NoFallback) { $res = 'pulado' }
            else { $res = 'padrao'; padrao $e }
        } catch { $erros += $_.Exception.Message }
    }
    if ($t.Undo) { try { & $t.Undo } catch { $erros += $_.Exception.Message } }
    Salva-Backup
    if ($erros.Count) { throw (($erros | Select-Object -Unique) -join '; ') }
    $res
}

function Estado($t) {
    $lista = @(Itens $t)
    if ($lista.Count -eq 0 -and -not $t.Test) { return 'na' }
    $ok = 0; $tot = 0
    foreach ($e in $lista) { $tot++; if (confere $e) { $ok++ } }
    if ($t.Test) { $tot++; if (& $t.Test) { $ok++ } }
    if ($ok -eq $tot) { 'on' } elseif ($ok -eq 0) { 'off' } else { 'meio' }
}

#endregion


