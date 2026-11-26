#region pagina checklist

function Monta-Checklist {
    $ListaChk.Children.Clear()
    $sec = [ordered]@{}

    $bios = @('Atualize a BIOS pela versão mais nova do site do fabricante da placa-mãe.')
    if ($global:cpu -eq 'amd') {
        $bios += 'Ligue o EXPO (ou XMP) da memória. Sem isso a RAM roda bem abaixo da velocidade que você pagou.'
        $bios += 'Precision Boost Overdrive (PBO) em Enabled. Se quiser ir além, Curve Optimizer em -10 ou -15 e teste.'
        if ($x3dDuplo) { $bios += 'Seu X3D tem dois CCDs: deixe o plano de energia em Equilibrado e a Xbox Game Bar instalada, o driver da AMD usa ela pra saber o que é jogo.' }
    } else {
        $bios += 'Ligue o XMP da memória. Sem isso a RAM roda bem abaixo da velocidade que você pagou.'
        if ($intel1314) { $bios += 'Use o perfil "Intel Default Settings" e microcode 0x12B ou mais novo. Isso evita a degradação da 13ª/14ª geração.' }
        $bios += 'Não desligue os núcleos E (eficiência). O Windows 11 sabe usar eles.'
    }
    $bios += 'Resizable BAR e Above 4G Decoding ligados (às vezes precisa desligar o CSM).'
    $sec['BIOS'] = $bios

    $drv = @()
    $drv += $(if ($global:cpu -eq 'amd') { 'Driver de chipset AMD: amd.com/support' } else { 'Driver de chipset Intel: pelo Intel Driver & Support Assistant' })
    $drv += $(switch ($global:gpu) { 'nvidia' { 'Driver Game Ready mais novo pelo app da NVIDIA' } 'amd' { 'Driver Adrenalin mais novo pelo AMD Software' } 'intel' { 'Driver Arc mais novo pelo Intel Graphics Software. A Intel melhora bastante o desempenho a cada versão' } })
    $sec['Drivers'] = $drv

    switch ($global:gpu) {
        'nvidia' { $sec['Painel de controle NVIDIA'] = @(
            'Gerenciar configurações 3D > Modo de gerenciamento de energia: Preferir desempenho máximo'
            'Modo de baixa latência: Ligado. Se o jogo tiver NVIDIA Reflex, use o Reflex no lugar'
            'Tamanho do cache do sombreador: 10 GB ou Ilimitado'
            'Com G-Sync: V-Sync ligado no painel, desligado no jogo, e limite o FPS 3 abaixo da taxa do monitor') }
        'amd' { $sec['AMD Software (Adrenalin)'] = @(
            'Radeon Anti-Lag ligado'
            'Radeon Chill e Enhanced Sync desligados'
            'FreeSync ligado, se o monitor suportar'
            'Smart Access Memory ligado (é o Resizable BAR da AMD)') }
        'intel' { $sec['Intel Arc'] = @(
            'Resizable BAR é obrigatório na Arc. Sem ele o FPS cai muito e dá engasgo'
            'Use XeSS nos jogos que têm'
            'Se for vídeo integrado (UHD/Iris), deixe a RAM em dual channel, faz diferença grande') }
    }

    $sec['Windows'] = @(
        'Configurações > Sistema > Tela > Avançado: taxa de atualização no máximo que o monitor aceita'
        'O cabo do monitor vai na placa de vídeo, não na placa-mãe'
        'Na aba Inicialização, desligue o que não precisa abrir com o Windows')

    foreach ($nome in $sec.Keys) {
        $h = txt $nome.ToUpper() 11 '#6E7787' -negrito
        $h.Margin = mg 2 $(if ($ListaChk.Children.Count) { 14 } else { 0 }) 0 8
        [void]$ListaChk.Children.Add($h)
        $c = cartao; $c.Padding = mg 18 14 18 6
        $sp = New-Object Windows.Controls.StackPanel
        foreach ($item in $sec[$nome]) {
            $l = New-Object Windows.Controls.DockPanel; $l.Margin = mg 0 0 0 10
            $bola = New-Object Windows.Shapes.Ellipse
            $bola.Width = 6; $bola.Height = 6; $bola.Fill = cor '#2FB36D'; $bola.VerticalAlignment = 'Top'; $bola.Margin = mg 0 7 12 0
            [Windows.Controls.DockPanel]::SetDock($bola, 'Left')
            [void]$l.Children.Add($bola)
            [void]$l.Children.Add((txt $item 13.5 '#D5DAE3' -quebra))
            [void]$sp.Children.Add($l)
        }
        $c.Child = $sp
        [void]$ListaChk.Children.Add($c)
    }
}

#endregion



