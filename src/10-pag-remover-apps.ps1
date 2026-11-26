#region pagina apps
# lista fechada. so entra aqui o que da pra tirar sem quebrar nada e que volta pela Store.
# Store, Calculadora, Fotos, Bloco de Notas, Paint, Terminal, Ferramenta de Captura, Segurança do Windows,
# Xbox Game Bar e Xbox Identity (login do Game Pass) e os frameworks NUNCA entram

$bloat = @(
    @{ Pkg = 'Microsoft.BingNews';                     Nome = 'Notícias';                       Rec = $true }
    @{ Pkg = 'Microsoft.BingWeather';                  Nome = 'Clima';                          Rec = $true }
    @{ Pkg = 'Microsoft.BingSearch';                   Nome = 'Pesquisa do Bing';               Rec = $true }
    @{ Pkg = 'Microsoft.Copilot';                      Nome = 'Copilot';                        Rec = $true }
    @{ Pkg = 'Microsoft.549981C3F5F10';                Nome = 'Cortana';                        Rec = $true }
    @{ Pkg = 'Microsoft.GetHelp';                      Nome = 'Obter Ajuda';                    Rec = $true }
    @{ Pkg = 'Microsoft.Getstarted';                   Nome = 'Dicas';                          Rec = $true }
    @{ Pkg = 'Microsoft.MicrosoftSolitaireCollection'; Nome = 'Microsoft Solitaire Collection'; Rec = $true }
    @{ Pkg = 'Microsoft.MicrosoftOfficeHub';           Nome = 'Microsoft 365 (atalho do Office)'; Rec = $true }
    @{ Pkg = 'Microsoft.OutlookForWindows';            Nome = 'Outlook (novo)';                 Rec = $true;  Nota = 'Se você lê e-mail por ele, deixe' }
    @{ Pkg = 'microsoft.windowscommunicationsapps';    Nome = 'Email e Calendário';             Rec = $true }
    @{ Pkg = 'MSTeams';                                Nome = 'Microsoft Teams';                Rec = $true;  Nota = 'Se usa pra trabalho ou escola, deixe' }
    @{ Pkg = 'MicrosoftTeams';                         Nome = 'Teams pessoal (antigo)';         Rec = $true }
    @{ Pkg = 'Microsoft.People';                       Nome = 'Pessoas';                        Rec = $true }
    @{ Pkg = 'Microsoft.PowerAutomateDesktop';         Nome = 'Power Automate';                 Rec = $true }
    @{ Pkg = 'Microsoft.Todos';                        Nome = 'Microsoft To Do';                Rec = $true }
    @{ Pkg = 'Microsoft.WindowsFeedbackHub';           Nome = 'Hub de Comentários';             Rec = $true }
    @{ Pkg = 'Microsoft.WindowsMaps';                  Nome = 'Mapas';                          Rec = $true }
    @{ Pkg = 'Microsoft.ZuneVideo';                    Nome = 'Filmes e TV';                    Rec = $true }
    @{ Pkg = 'Clipchamp.Clipchamp';                    Nome = 'Clipchamp';                      Rec = $true }
    @{ Pkg = 'Microsoft.MixedReality.Portal';          Nome = 'Portal de Realidade Misturada';  Rec = $true }
    @{ Pkg = 'Microsoft.SkypeApp';                     Nome = 'Skype';                          Rec = $true }
    @{ Pkg = 'Microsoft.Microsoft3DViewer';            Nome = 'Visualizador 3D';                Rec = $true }
    @{ Pkg = 'Microsoft.MSPaint';                      Nome = 'Paint 3D';                       Rec = $true;  Nota = 'O Paint normal continua' }
    @{ Pkg = 'Microsoft.Print3D';                      Nome = 'Print 3D';                       Rec = $true }
    @{ Pkg = 'Microsoft.Wallet';                       Nome = 'Carteira';                       Rec = $true }
    @{ Pkg = 'Microsoft.Messaging';                    Nome = 'Mensagens';                      Rec = $true }
    @{ Pkg = 'Microsoft.OneConnect';                   Nome = 'Planos de Celular';              Rec = $true }
    @{ Pkg = 'Microsoft.Windows.DevHome';              Nome = 'Dev Home';                       Rec = $true }
    @{ Pkg = 'MicrosoftCorporationII.MicrosoftFamily'; Nome = 'Microsoft Family';               Rec = $true }
    @{ Pkg = 'Microsoft.XboxApp';                      Nome = 'Xbox Console Companion (antigo)'; Rec = $true }
    @{ Pkg = 'Microsoft.ZuneMusic';                    Nome = 'Media Player';                   Rec = $false; Nota = 'É o player de música e vídeo padrão' }
    @{ Pkg = 'Microsoft.GamingApp';                    Nome = 'App Xbox';                       Rec = $false; Nota = 'Precisa dele pro Game Pass no PC' }
    @{ Pkg = 'MicrosoftCorporationII.QuickAssist';     Nome = 'Assistência Rápida';             Rec = $false; Nota = 'Usado pra alguém acessar seu PC e ajudar' }
    @{ Pkg = 'Microsoft.YourPhone';                    Nome = 'Vincular ao Celular';            Rec = $false }
    @{ Pkg = 'Microsoft.MicrosoftStickyNotes';         Nome = 'Notas Autoadesivas';             Rec = $false }
    @{ Pkg = 'Microsoft.WindowsSoundRecorder';         Nome = 'Gravador de Som';                Rec = $false }
    @{ Pkg = 'Microsoft.WindowsAlarms';                Nome = 'Relógio e Alarmes';              Rec = $false }
    @{ Pkg = 'Microsoft.Office.OneNote';               Nome = 'OneNote';                        Rec = $false }

    @{ Pkg = 'king.com.*';                             Nome = 'Jogos da King (Candy Crush)';    Rec = $true;  Ext = $true }
    @{ Pkg = 'Disney.37853FC22B2CE';                   Nome = 'Disney+';                        Rec = $true;  Ext = $true }
    @{ Pkg = 'BytedancePte.Ltd.TikTok';                Nome = 'TikTok';                         Rec = $true;  Ext = $true }
    @{ Pkg = 'FACEBOOK.317180B0BB486';                 Nome = 'Facebook / Messenger';           Rec = $true;  Ext = $true }
    @{ Pkg = 'Facebook.InstagramBeta';                 Nome = 'Instagram';                      Rec = $true;  Ext = $true }
    @{ Pkg = 'AmazonVideo.PrimeVideo';                 Nome = 'Prime Video';                    Rec = $true;  Ext = $true }
    @{ Pkg = '7EE7776C.LinkedInforWindows';            Nome = 'LinkedIn';                       Rec = $true;  Ext = $true }
    @{ Pkg = '22364Disney.ESPNBetaPWA';                Nome = 'ESPN';                           Rec = $true;  Ext = $true }
    @{ Pkg = 'AdobeSystemsIncorporated.AdobePhotoshopExpress'; Nome = 'Photoshop Express';      Rec = $true;  Ext = $true }
    @{ Pkg = 'SpotifyAB.SpotifyMusic';                 Nome = 'Spotify';                        Rec = $false; Ext = $true; Nota = 'Se você usa, deixe' }
    @{ Pkg = '4DF9E0F8.Netflix';                       Nome = 'Netflix';                        Rec = $false; Ext = $true }
)

function Nome-App($pkg) {
    $b = $bloat | Where-Object { $pkg -like $_.Pkg } | Select-Object -First 1
    $(if ($b) { $b.Nome } else { $pkg })
}


# ---------- onedrive ----------
# nao e app da Store, tem desinstalador proprio. a pasta do OneDrive (com os arquivos) NUNCA e apagada

function OneDrive-Info {
    $r = @{ Inst = $false; Exe = $null; Args = '/uninstall'; Pastas = @() }
    foreach ($k in 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\OneDriveSetup.exe',
                   'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\OneDriveSetup.exe',
                   'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\OneDriveSetup.exe') {
        $u = (Get-ItemProperty $k -ErrorAction SilentlyContinue).UninstallString
        if (-not $u) { continue }
        # vem tipo: "C:\...\OneDriveSetup.exe"  /uninstall /allusers
        if ($u -match '^\s*"([^"]+)"\s*(.*)$') { $r.Exe = $matches[1]; $r.Args = $matches[2] }
        elseif ($u -match '^\s*(\S+\.exe)\s*(.*)$') { $r.Exe = $matches[1]; $r.Args = $matches[2] }
        if ($r.Exe -and (Test-Path $r.Exe)) { $r.Inst = $true; break }
    }
    # instalacao antiga que nao registra desinstalador
    if (-not $r.Inst -and (Test-Path "$env:LOCALAPPDATA\Microsoft\OneDrive\OneDrive.exe")) {
        foreach ($exe in "$env:SystemRoot\System32\OneDriveSetup.exe", "$env:SystemRoot\SysWOW64\OneDriveSetup.exe") {
            if (Test-Path $exe) { $r.Inst = $true; $r.Exe = $exe; $r.Args = '/uninstall'; break }
        }
    }
    if (-not $r.Args) { $r.Args = '/uninstall' }

    $p = @()
    foreach ($a in @(Get-ChildItem 'HKCU:\Software\Microsoft\OneDrive\Accounts' -ErrorAction SilentlyContinue)) {
        $f = (Get-ItemProperty $a.PSPath -ErrorAction SilentlyContinue).UserFolder
        if ($f) { $p += $f }
    }
    foreach ($v in $env:OneDrive, $env:OneDriveConsumer, $env:OneDriveCommercial) { if ($v) { $p += $v } }
    $r.Pastas = @($p | Where-Object { Test-Path -LiteralPath $_ } | ForEach-Object { $_.TrimEnd('\') } | Sort-Object -Unique)
    $r
}

# pastas do windows (Area de Trabalho, Documentos, Imagens) que foram jogadas pra dentro do OneDrive
function OneDrive-PastasMovidas($pastas) {
    $usf = Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders' -ErrorAction SilentlyContinue
    $nomes = [ordered]@{ Desktop = 'Área de Trabalho'; Personal = 'Documentos'; 'My Pictures' = 'Imagens' }
    $r = @()
    foreach ($k in $nomes.Keys) {
        $v = [Environment]::ExpandEnvironmentVariables("$($usf.$k)")
        foreach ($od in $pastas) { if ($v -and $v.StartsWith($od, [StringComparison]::OrdinalIgnoreCase)) { $r += $nomes[$k] } }
    }
    @($r | Sort-Object -Unique)
}

function Cartao-OneDrive {
    $od = OneDrive-Info
    $c = cartao
    $c.Margin = mg 0 0 0 18
    $g = linha-grid
    $sp = New-Object Windows.Controls.StackPanel
    $sp.VerticalAlignment = 'Center'
    [void]$sp.Children.Add((txt 'OneDrive' 14))
    $desc = $(if ($od.Inst) { 'Fica sincronizando em segundo plano e usando disco e internet. Seus arquivos não são apagados, só o programa sai' } else { 'Não está instalado neste PC' })
    $d = txt $desc 11.5 '#8A93A3' -quebra; $d.Margin = mg 0 2 12 0
    [void]$sp.Children.Add($d)
    [void]$g.Children.Add($sp)
    if ($od.Inst) {
        $bt = New-Object Windows.Controls.Button
        $bt.Content = 'Remover OneDrive'
        $bt.Background = cor '#00000000'; $bt.BorderBrush = cor '#5A2E32'; $bt.Foreground = cor '#FF9C9C'
        $bt.Padding = mg 16 8 16 8; $bt.Margin = mg 16 0 0 0; $bt.VerticalAlignment = 'Center'
        $bt.Add_Click({ Remove-OneDrive })
        [Windows.Controls.Grid]::SetColumn($bt, 2); [void]$g.Children.Add($bt)
    } else {
        $e = etiqueta 'Não instalado' '#20252E' '#8A93A3'; [Windows.Controls.Grid]::SetColumn($e, 2); [void]$g.Children.Add($e)
    }
    $c.Child = $g
    $c
}

function Remove-OneDrive {
    if ($global:ocupado) { return }
    $od = OneDrive-Info
    if (-not $od.Inst) { Avisa 'O OneDrive não está instalado.'; return }
    Ocupado $true; $Barra.Value = 10
    Log 'conferindo os arquivos do OneDrive antes de remover...'

    # arquivo "so na nuvem" tem o atributo RECALL_ON_DATA_ACCESS (0x400000) ou Offline. so le, nao baixa nada
    $nuvem = 0; $incompleto = $false
    if ($od.Pastas.Count) {
        $j = Start-Job -ArgumentList ($od.Pastas -join '|') -ScriptBlock {
            param($ps)
            $n = 0
            foreach ($p in $ps.Split('|')) {
                Get-ChildItem -LiteralPath $p -Recurse -Force -File -ErrorAction SilentlyContinue | ForEach-Object {
                    if (([int]$_.Attributes -band 0x400000) -or ([int]$_.Attributes -band 0x1000)) { $n++ }
                }
            }
            $n
        }
        $ini = Get-Date
        while ($j.State -eq 'Running') {
            if (((Get-Date) - $ini).TotalSeconds -gt 40) { Stop-Job $j; $incompleto = $true; break }
            Bombeia; Start-Sleep -Milliseconds 40
        }
        if (-not $incompleto) { $nuvem = [int]"$(Receive-Job $j)" }
        Remove-Job $j -Force
    }
    $movidas = OneDrive-PastasMovidas $od.Pastas
    $Barra.Value = 30

    $msg = "Vou desinstalar o OneDrive.`n`nSeus arquivos NÃO serão apagados."
    if ($od.Pastas.Count) { $msg += " A pasta $($od.Pastas -join ', ') continua no PC com tudo que já está baixado." }
    $icone = 'Question'
    if ($nuvem -gt 0) {
        $msg += "`n`nATENÇÃO: $nuvem arquivo(s) estão só na nuvem (os que têm o ícone de nuvem). Depois de remover, eles não abrem mais pelo PC, só pelo site onedrive.com.`nSe quiser eles no PC, cancele, abra o OneDrive, clique com o botão direito na pasta e escolha 'Sempre manter neste dispositivo'."
        $icone = 'Warning'
    }
    if ($incompleto) {
        $msg += "`n`nNão deu tempo de conferir todos os arquivos (pasta muito grande). Se você usa arquivos só na nuvem, confira antes."
        $icone = 'Warning'
    }
    if ($movidas.Count) {
        $quais = $(if ($movidas.Count -eq 1) { "A pasta $($movidas[0]) está" } else { "As pastas $(($movidas[0..($movidas.Count - 2)]) -join ', ') e $($movidas[-1]) estão" })
        $msg += "`n`n$quais dentro do OneDrive. Continua funcionando normal, só para de sincronizar."
    }
    $msg += "`n`nDá pra instalar de novo quando quiser pelo site da Microsoft.`n`nContinuar?"

    if (-not (Pergunta $msg $icone)) { Log 'remoção do OneDrive cancelada'; Ocupado $false; $Barra.Value = 0; return }

    Log 'fechando o OneDrive e rodando o desinstalador...'
    Get-Process OneDrive -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
    Start-Sleep -Milliseconds 800
    $Barra.Value = 50
    try {
        $pr = Start-Process -FilePath $od.Exe -ArgumentList $od.Args -PassThru -ErrorAction Stop
        $ini = Get-Date
        while (-not $pr.HasExited -and ((Get-Date) - $ini).TotalSeconds -lt 180) { Bombeia; Start-Sleep -Milliseconds 40 }
    } catch { Log "erro ao rodar o desinstalador: $($_.Exception.Message)" }
    $Barra.Value = 100

    if ((OneDrive-Info).Inst) { Log 'o OneDrive ainda aparece instalado. Pode precisar reiniciar ou remover por Configurações > Apps.' }
    else {
        Log 'OneDrive removido. seus arquivos continuam na pasta dele'
        try { Add-Content -Path "$pasta\apps-removidos.txt" -Value "$(Get-Date -Format 'yyyy-MM-dd HH:mm')  OneDrive  (reinstalar: microsoft.com/onedrive)" -Encoding UTF8 } catch {}
    }
    Ocupado $false
    Monta-Apps
}

function Monta-Apps {
    $ListaApps.Children.Clear()
    $TxtResumoApps.Text = 'Procurando os apps instalados...'
    [void]$ListaApps.Children.Add((Cartao-OneDrive))
    Bombeia
    $j = Start-Job { Get-AppxPackage -AllUsers -ErrorAction SilentlyContinue | ForEach-Object { $_.Name } | Sort-Object -Unique }
    while ($j.State -eq 'Running') { Bombeia; Start-Sleep -Milliseconds 40 }
    $inst = @(Receive-Job $j); Remove-Job $j -Force

    $achados = 0
    foreach ($ext in $false, $true) {
        $lista = @($bloat | Where-Object { [bool]$_.Ext -eq $ext })
        $titulo = $(if ($ext) { 'PROPAGANDA DE OUTRAS EMPRESAS' } else { 'APPS DA MICROSOFT' })
        $cab = $null
        foreach ($b in $lista) {
            $b.Sw = $null
            $b.Tem = @($inst | Where-Object { $_ -like $b.Pkg })
            if (-not $b.Tem.Count) { continue }
            if (-not $cab) {
                $cab = txt $titulo 11 '#6E7787' -negrito
                $cab.Margin = $(if ($ListaApps.Children.Count -gt 1) { mg 2 18 0 8 } else { mg 2 0 0 8 })
                [void]$ListaApps.Children.Add($cab)
            }
            $achados++
            $c = cartao
            $g = linha-grid
            $sp = New-Object Windows.Controls.StackPanel
            $sp.VerticalAlignment = 'Center'
            [void]$sp.Children.Add((txt $b.Nome 14))
            $d = txt $(if ($b.Nota) { $b.Nota } else { $b.Tem[0] }) 11.5 $(if ($b.Nota) { '#C9A86A' } else { '#5F6878' })
            $d.Margin = mg 0 2 12 0
            [void]$sp.Children.Add($d)
            [void]$g.Children.Add($sp)
            if ($b.Rec) { $e = etiqueta 'Recomendado' '#16301F' '#5FD38A'; [Windows.Controls.Grid]::SetColumn($e, 1); [void]$g.Children.Add($e) }
            $sw = New-Object Windows.Controls.CheckBox
            $sw.Style = $estiloSw; $sw.VerticalAlignment = 'Center'; $sw.Margin = mg 16 0 0 0
            $sw.IsChecked = [bool]$b.Rec
            [Windows.Controls.Grid]::SetColumn($sw, 2); [void]$g.Children.Add($sw)
            $b.Sw = $sw
            $sw.Add_Click({ Conta-Apps })
            $c.Child = $g
            Linha-Clicavel $c $sw
            [void]$ListaApps.Children.Add($c)
        }
    }
    if (-not $achados) {
        [void]$ListaApps.Children.Add((txt 'Nenhum app inútil encontrado. Seu Windows já está limpo.' 13 '#8A93A3'))
        $TxtResumoApps.Text = 'Nada pra remover.'
    } else {
        Conta-Apps
        $TxtResumoApps.Text = "$achados apps de fábrica encontrados. Tudo aqui dá pra baixar de novo na Microsoft Store. O que o Windows precisa nem aparece na lista."
    }
}

$LnkAppsRec.Add_MouseLeftButtonUp({ if ($global:ocupado) { return }; foreach ($b in $bloat) { if ($b.Sw) { $b.Sw.IsChecked = [bool]$b.Rec } }; Conta-Apps })
$LnkAppsNada.Add_MouseLeftButtonUp({ if ($global:ocupado) { return }; foreach ($b in $bloat) { if ($b.Sw) { $b.Sw.IsChecked = $false } }; Conta-Apps })

$BtnRemoverApps.Add_Click({
    if ($global:ocupado) { return }
    $sel = @($bloat | Where-Object { $_.Sw -and $_.Sw.IsChecked })
    if (-not $sel.Count) { Avisa 'Marca pelo menos um app.'; return }
    $nomesTela = ($sel | ForEach-Object { $_.Nome }) -join ', '
    if (-not (Pergunta "Remover $($sel.Count) app(s)?`n`n$nomesTela`n`nDá pra baixar qualquer um de novo na Microsoft Store." 'Warning')) { return }

    Ocupado $true; $Barra.Value = 0
    $pkgs = @($sel | ForEach-Object { $_.Tem }) | Sort-Object -Unique
    $prov = [bool]$ChkProv.IsChecked
    Log "removendo $($pkgs.Count) pacote(s)..."

    $j = Start-Job -ArgumentList ($pkgs -join ';'), $prov -ScriptBlock {
        param($nomes, $prov)
        foreach ($n in $nomes.Split(';')) {
            $res = 'ok'
            try {
                foreach ($p in @(Get-AppxPackage -AllUsers -Name $n -ErrorAction SilentlyContinue)) {
                    try { Remove-AppxPackage -Package $p.PackageFullName -AllUsers -ErrorAction Stop }
                    catch { Remove-AppxPackage -Package $p.PackageFullName -ErrorAction Stop }   # windows mais velho nao tem -AllUsers
                }
                if ($prov) {
                    Get-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -eq $n } |
                        Remove-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue | Out-Null
                }
            } catch { $res = $_.Exception.Message }
            "$n|$res"
        }
    }

    $feitos = 0; $removidos = @()
    while ($true) {
        foreach ($r in @(Receive-Job $j)) {
            $par = "$r".Split('|', 2)
            $feitos++
            if ($par[1] -eq 'ok') { Log "removido  $(Nome-App $par[0])"; $removidos += $par[0] }
            else { Log "erro      $(Nome-App $par[0]): $($par[1])" }
            $Barra.Value = [math]::Round($feitos / $pkgs.Count * 100)
        }
        if ($j.State -ne 'Running' -and -not $j.HasMoreData) { break }
        Bombeia; Start-Sleep -Milliseconds 40
    }
    Remove-Job $j -Force

    if ($removidos.Count) {
        $linhas = $removidos | ForEach-Object { "$(Get-Date -Format 'yyyy-MM-dd HH:mm')  $_  ($(Nome-App $_))" }
        try { Add-Content -Path "$pasta\apps-removidos.txt" -Value $linhas -Encoding UTF8 } catch {}
    }
    Log "pronto. $($removidos.Count) removido(s). a lista fica em $pasta\apps-removidos.txt"
    Ocupado $false
    Monta-Apps
})

#endregion


