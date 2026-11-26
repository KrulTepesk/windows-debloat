#region pagina instalar
# instala pelo winget (o instalador de linha de comando do proprio windows). os IDs sao os
# do repositorio oficial microsoft/winget-pkgs. Reg = nome no "Programas e Recursos", pra saber se ja tem

$catalogo = [ordered]@{
    'COMUNICAÇÃO' = @(
        @{ Nome = 'Discord';      Id = 'Discord.Discord';                  Reg = 'Discord';            Desc = 'Chat de voz e texto' }
        @{ Nome = 'TeamSpeak 3';  Id = 'TeamSpeakSystems.TeamSpeakClient'; Reg = 'TeamSpeak 3*';       Desc = 'Voz com pouca latência pra clã e guilda' }
    )
    'LOJAS E LAUNCHERS' = @(
        @{ Nome = 'Steam';        Id = 'Valve.Steam';                      Reg = 'Steam';              Desc = 'Loja e biblioteca de jogos da Valve' }
        @{ Nome = 'Epic Games';   Id = 'EpicGames.EpicGamesLauncher';      Reg = 'Epic Games Launcher'; Desc = 'Loja da Epic, com jogo grátis toda semana' }
        @{ Nome = 'Battle.net';   Id = 'Blizzard.BattleNet';               Reg = 'Battle.net';         Desc = 'Launcher da Blizzard (WoW, Diablo, Overwatch, CoD)' }
    )
    'JOGOS' = @(
        @{ Nome = 'League of Legends'; Id = 'RiotGames.LeagueOfLegends.BR'; Reg = 'League of Legends*'; Desc = 'Servidor Brasil. Instala junto o Riot Client' }
        @{ Nome = 'Minecraft';    Id = 'Mojang.MinecraftLauncher';         Reg = 'Minecraft Launcher*'; Appx = 'Microsoft.4297127D64EC6'; Desc = 'Launcher oficial (Java e Bedrock). Precisa ter a conta comprada' }
    )
    'FERRAMENTAS PARA JOGOS' = @(
        @{ Nome = 'ExitLag';      Id = $null; Url = 'https://exitlag.com/exitlag-app-download'; Reg = 'ExitLag*'; Desc = 'Diminui o ping trocando a rota da conexão. Não está no winget, então abre o site oficial' }
        @{ Nome = 'CurseForge';   Id = 'Overwolf.CurseForge';              Reg = 'CurseForge*';        Desc = 'Gerenciador de mods (Minecraft, WoW e outros)' }
    )
}

function Acha-Winget {
    $c = Get-Command winget.exe -ErrorAction SilentlyContinue
    if ($c) { return $c.Source }
    # rodando como admin as vezes o atalho do winget nao esta no PATH
    $pk = Get-AppxPackage Microsoft.DesktopAppInstaller -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($pk -and (Test-Path "$($pk.InstallLocation)\winget.exe")) { return "$($pk.InstallLocation)\winget.exe" }
    $null
}

function Programas-Instalados {
    if ($null -ne $global:cacheProgs) { return $global:cacheProgs }
    $chaves = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*',
              'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*',
              'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*'
    $global:cacheProgs = @(Get-ItemProperty $chaves -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName } | ForEach-Object { $_.DisplayName })
    $global:cacheProgs
}

function Ja-Tem($a, $progs) {
    if ($a.Appx -and (Get-AppxPackage $a.Appx -ErrorAction SilentlyContinue)) { return $true }
    [bool]($progs | Where-Object { $_ -like $a.Reg } | Select-Object -First 1)
}

function Monta-Instalar {
    $ListaInst.Children.Clear()
    if (-not $global:winget) { $global:winget = Acha-Winget }
    $progs = Programas-Instalados

    if (-not $winget) {
        $c = cartao; $c.BorderBrush = cor '#5A4A2A'
        $g = linha-grid
        $sp = New-Object Windows.Controls.StackPanel
        [void]$sp.Children.Add((txt 'O winget não está no seu Windows' 14 '#FFC46B'))
        $d = txt 'É o "Instalador de Aplicativo" da Microsoft. Sem ele só dá pra abrir o site de cada app. Instale pela Store e volte aqui.' 11.5 '#8A93A3' -quebra
        $d.Margin = mg 0 2 12 0; [void]$sp.Children.Add($d)
        [void]$g.Children.Add($sp)
        $bt = New-Object Windows.Controls.Button
        $bt.Content = 'Abrir na Store'; $bt.Padding = mg 14 7 14 7; $bt.VerticalAlignment = 'Center'
        $bt.Add_Click({ Start-Process 'ms-windows-store://pdp/?productid=9NBLGGH4NNS1' })
        [Windows.Controls.Grid]::SetColumn($bt, 2); [void]$g.Children.Add($bt)
        $c.Child = $g; [void]$ListaInst.Children.Add($c)
    }

    $tem = 0; $total = 0
    foreach ($cat in $catalogo.Keys) {
        $h = txt $cat 11 '#6E7787' -negrito
        $h.Margin = $(if ($ListaInst.Children.Count) { mg 2 18 0 8 } else { mg 2 0 0 8 })
        [void]$ListaInst.Children.Add($h)
        foreach ($a in $catalogo[$cat]) {
            $total++
            $instalado = Ja-Tem $a $progs
            if ($instalado) { $tem++ }
            $c = cartao
            $g = linha-grid
            $sp = New-Object Windows.Controls.StackPanel
            $sp.VerticalAlignment = 'Center'
            [void]$sp.Children.Add((txt $a.Nome 14))
            $d = txt $a.Desc 11.5 '#8A93A3' -quebra; $d.Margin = mg 0 2 12 0
            [void]$sp.Children.Add($d)
            [void]$g.Children.Add($sp)

            if ($instalado) { $e = etiqueta 'Instalado' '#16301F' '#5FD38A'; [Windows.Controls.Grid]::SetColumn($e, 1); [void]$g.Children.Add($e) }

            $bt = New-Object Windows.Controls.Button
            $bt.Padding = mg 16 7 16 7; $bt.Margin = mg 12 0 0 0; $bt.VerticalAlignment = 'Center'; $bt.MinWidth = 104
            $bt.Tag = $a
            if (-not $a.Id) {
                $bt.Content = 'Abrir site'
            } elseif ($instalado) {
                $bt.Content = 'Atualizar'
            } else {
                $bt.Content = 'Instalar'
                $bt.Background = cor '#2FB36D'; $bt.BorderBrush = cor '#2FB36D'; $bt.Foreground = cor '#FFFFFF'
            }
            if ($a.Id -and -not $winget) { $bt.IsEnabled = $false }
            $bt.Add_Click({ Instala-App $this.Tag })
            [Windows.Controls.Grid]::SetColumn($bt, 2); [void]$g.Children.Add($bt)
            $c.Child = $g
            [void]$ListaInst.Children.Add($c)
        }
    }
    $TxtResumoInst.Text = "Baixa e instala direto pelo winget, o instalador de linha de comando do Windows, sempre da fonte oficial. $tem de $total já estão no seu PC."
}

function Instala-App($a) {
    if ($global:ocupado) { return }
    if (-not $a.Id) {
        Log "abrindo o site oficial do $($a.Nome)"
        Start-Process $a.Url
        return
    }
    if (-not $winget) { Avisa 'O winget não foi encontrado.'; return }

    $wgArgs = "install --id $($a.Id) --exact --source winget --accept-source-agreements --accept-package-agreements --silent"
    Ocupado $true; $Barra.Value = 0
    Log "instalando $($a.Nome)..."
    Log "> winget $wgArgs"
    $codigo = $null
    try {
        # janela do cmd aparece mostrando o download. o programa espera ela terminar
        $pr = Start-Process -FilePath $winget -ArgumentList $wgArgs -PassThru -ErrorAction Stop
        $null = $pr.Handle    # sem isso o ExitCode as vezes volta vazio
        $ini = Get-Date
        while (-not $pr.HasExited) {
            $seg = ((Get-Date) - $ini).TotalSeconds
            $Barra.Value = [math]::Min(95, [math]::Round($seg / 3))   # so pra mostrar que esta andando
            if ($seg -gt 1800) { Log 'passou de 30 minutos, parei de esperar. a instalação pode continuar sozinha'; break }
            Bombeia; Start-Sleep -Milliseconds 40
        }
        if ($pr.HasExited) { $codigo = $pr.ExitCode }
    } catch { Log "erro ao chamar o winget: $($_.Exception.Message)" }

    $Barra.Value = 100
    switch ($codigo) {
        0           { Log "ok     $($a.Nome) instalado" }
        -1978335189 { Log "$($a.Nome) já está na versão mais nova" }
        -1978335212 { Log "erro   o winget não achou o $($a.Nome). tente atualizar o Instalador de Aplicativo na Store" }
        -1978335135 { Log "$($a.Nome) já está instalado" }
        $null       { }
        default     { Log ("erro   $($a.Nome) terminou com código 0x{0:X8}. tente instalar pelo site oficial" -f $codigo) }
    }
    Ocupado $false
    $global:cacheProgs = $null
    Monta-Instalar
}

#endregion


