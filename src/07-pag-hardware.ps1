#region pagina hardware

$fabs = @{
    cpu = @(
        @{ Id = 'amd';    Nome = 'AMD';    Linha = 'Ryzen, Threadripper';  Cor = '#ED1C24' }
        @{ Id = 'intel';  Nome = 'Intel';  Linha = 'Core, Core Ultra';     Cor = '#3B8BEB' }
    )
    gpu = @(
        @{ Id = 'nvidia'; Nome = 'NVIDIA'; Linha = 'GeForce RTX / GTX';    Cor = '#76B900' }
        @{ Id = 'amd';    Nome = 'AMD';    Linha = 'Radeon RX';            Cor = '#ED1C24' }
        @{ Id = 'intel';  Nome = 'Intel';  Linha = 'Arc / Iris / UHD';     Cor = '#3B8BEB' }
    )
}
$nomeCpu = @{ amd = 'AMD'; intel = 'Intel' }
$nomeGpu = @{ nvidia = 'NVIDIA'; amd = 'AMD Radeon'; intel = 'Intel' }

function Monta-Cartoes($grid, $tipo) {
    $grid.Children.Clear()
    $ultimo = $fabs[$tipo][-1].Id
    foreach ($f in $fabs[$tipo]) {
        $b = New-Object Windows.Controls.Border
        $b.CornerRadius = [Windows.CornerRadius]::new(12)
        $b.BorderThickness = mg 2 2 2 2
        $b.Padding = mg 18 16 18 18
        $b.Margin = $(if ($f.Id -eq $ultimo) { mg 0 0 0 0 } else { mg 0 0 12 0 })
        $b.Cursor = [Windows.Input.Cursors]::Hand
        $b.Tag = @{ Tipo = $tipo; Id = $f.Id; Cor = $f.Cor }

        $sp = New-Object Windows.Controls.StackPanel
        $barra = New-Object Windows.Shapes.Rectangle
        $barra.Height = 4; $barra.Width = 34; $barra.RadiusX = 2; $barra.RadiusY = 2
        $barra.Fill = cor $f.Cor; $barra.HorizontalAlignment = 'Left'; $barra.Margin = mg 0 0 0 14
        [void]$sp.Children.Add($barra)
        [void]$sp.Children.Add((txt $f.Nome 20 '#FFFFFF' -negrito))
        [void]$sp.Children.Add((txt $f.Linha 12.5 '#8A93A3'))

        $achou = $null
        if ($tipo -eq 'cpu' -and $f.Id -eq $cpuAchado) { $achou = $cpuNome }
        if ($tipo -eq 'gpu') { $p = Placa $f.Id; if ($p) { $achou = $p.Name } }
        if ($achou) {
            $m = txt $achou 12 '#C9CFDA' -quebra; $m.Margin = mg 0 14 0 8
            [void]$sp.Children.Add($m)
            $e = etiqueta 'Encontrado no seu PC' '#16301F' '#5FD38A'; $e.HorizontalAlignment = 'Left'
            [void]$sp.Children.Add($e)
        } else {
            $m = txt 'Não encontrado' 12 '#5A6271'; $m.Margin = mg 0 14 0 0
            [void]$sp.Children.Add($m)
        }
        $b.Child = $sp
        $b.Add_MouseLeftButtonUp({
            if ($global:ocupado) { return }
            $tg = $this.Tag
            if ($tg.Tipo -eq 'cpu') { $global:cpu = $tg.Id } else { $global:gpu = $tg.Id }
            Pinta-Cartoes
        })
        [void]$grid.Children.Add($b)
    }
}

function Pinta-Cartoes {
    foreach ($g in $GridCpu, $GridGpu) {
        foreach ($b in $g.Children) {
            $sel = $(if ($b.Tag.Tipo -eq 'cpu') { $global:cpu } else { $global:gpu })
            if ($b.Tag.Id -eq $sel) { $b.BorderBrush = cor $b.Tag.Cor; $b.Background = cor '#1A1F28' }
            else { $b.BorderBrush = cor '#1E232C'; $b.Background = cor '#161A21' }
        }
    }
}

#endregion


