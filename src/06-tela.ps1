#region tela

[xml]$xaml = @'
{{XAML}}
'@

$win = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xaml))
$nomes = 'TxtPcCpu TxtPcGpu TxtPcRam TxtPcRamAviso TxtBkp NavHw NavDiag PgDiag LnkDiagDeNovo TxtResumoDiag ListaDiag NavOpt NavIni NavApps NavInst NavChk PgApps PgInst TxtResumoInst ListaInst LnkAppsRec LnkAppsNada TxtResumoApps ListaApps BtnRemoverApps ChkProv BtnMin BtnFechar PgHw PgOpt PgIni PgChk ' +
         'GridCpu GridGpu BtnContinuar LnkPendentes LnkNada TxtResumo ListaOpt BtnDesfazer BtnAplicar ChkPonto ' +
         'LnkAtualizar TxtResumoIni ListaIni ListaChk Barra TxtLog TxtVersao TxtPcTipo LnkRelatorio LnkExe BoxUpdate TxtUpdate LnkBaixar ' +
         'ChipEq ChipComp ChipPers LnkAtalho BoxReiniciar LnkReiniciar LnkStatus LnkCopiarLog LnkPastaLog LnkRecolher'
foreach ($n in $nomes.Split(' ')) { Set-Variable -Name $n -Value $win.FindName($n) -Scope Global }

$conv = New-Object Windows.Media.BrushConverter
function cor($hex) { $conv.ConvertFrom($hex) }
function mg($l, $t, $r, $b) { [Windows.Thickness]::new($l, $t, $r, $b) }
$estiloSw = $win.FindResource('Sw')

function txt($s, $tam = 13, $c = '#E7E9EE', [switch]$quebra, [switch]$negrito) {
    $t = New-Object Windows.Controls.TextBlock
    $t.Text = $s; $t.FontSize = $tam; $t.Foreground = cor $c
    if ($quebra) { $t.TextWrapping = 'Wrap' }
    if ($negrito) { $t.FontWeight = [Windows.FontWeights]::SemiBold }
    $t
}
function etiqueta($s, $fundo, $c) {
    $b = New-Object Windows.Controls.Border
    $b.CornerRadius = [Windows.CornerRadius]::new(6)
    $b.Padding = mg 8 2 8 3
    $b.VerticalAlignment = 'Center'
    $b.Child = txt $s 11 $c
    if ($fundo) { $b.Background = cor $fundo }
    if (-not $s) { $b.Visibility = 'Collapsed' }
    $b
}
function muda-etiqueta($b, $s, $fundo, $c) {
    $b.Child.Text = $s; $b.Child.Foreground = cor $c; $b.Background = cor $fundo
    $b.Visibility = $(if ($s) { 'Visible' } else { 'Collapsed' })
}
function linha-grid {
    $g = New-Object Windows.Controls.Grid
    foreach ($w in '*', 'Auto', 'Auto') {
        $c = New-Object Windows.Controls.ColumnDefinition
        $c.Width = $(if ($w -eq '*') { [Windows.GridLength]::new(1, 'Star') } else { [Windows.GridLength]::Auto })
        $g.ColumnDefinitions.Add($c)
    }
    $g
}
# a linha inteira liga/desliga a chave (nao precisa acertar a bolinha) e acende ao passar o mouse
function Dentro-De-Botao($orig, $raiz) {
    $x = $orig
    while ($x -and $x -ne $raiz) {
        if ($x -is [Windows.Controls.Primitives.ButtonBase]) { return $true }
        try { $x = [Windows.Media.VisualTreeHelper]::GetParent($x) } catch { return $false }
    }
    $false
}
function Linha-Clicavel($c, $sw) {
    $c.Tag = $sw
    $c.Cursor = [Windows.Input.Cursors]::Hand
    $c.Add_MouseEnter({ $this.Background = cor '#1A1F28' })
    $c.Add_MouseLeave({ $this.Background = cor '#161A21' })
    $c.Add_MouseLeftButtonUp({
        if ($global:ocupado) { return }
        if (Dentro-De-Botao $_.OriginalSource $this) { return }
        $s = $this.Tag
        if (-not $s -or -not $s.IsEnabled) { return }
        $s.IsChecked = -not $s.IsChecked
        $s.RaiseEvent((New-Object Windows.RoutedEventArgs ([Windows.Controls.Primitives.ButtonBase]::ClickEvent)))
    })
}

function cartao {
    $b = New-Object Windows.Controls.Border
    $b.Background = cor '#161A21'
    $b.BorderBrush = cor '#1E232C'
    $b.BorderThickness = mg 1 1 1 1
    $b.CornerRadius = [Windows.CornerRadius]::new(10)
    $b.Padding = mg 16 12 16 12
    $b.Margin = mg 0 0 0 8
    $b
}

function Bombeia { $win.Dispatcher.Invoke([Action]{}, [Windows.Threading.DispatcherPriority]::Background) }
function Log($m) {
    $l = "$(Get-Date -Format HH:mm:ss)  $m"
    $TxtLog.AppendText("$l`r`n"); $TxtLog.ScrollToEnd()
    try { Add-Content -Path $arqLog -Value "$(Get-Date -Format yyyy-MM-dd) $l" -Encoding UTF8 } catch {}
    Bombeia
}
function Ocupado($s) { $global:ocupado = $s; foreach ($x in $BtnAplicar, $BtnDesfazer, $ListaOpt, $ListaIni, $BtnContinuar, $BtnRemoverApps, $ListaApps, $ListaInst) { $x.IsEnabled = -not $s } }
function Pergunta($msg, $ico = 'Question') { [Windows.MessageBox]::Show($win, $msg, 'Windows Debloat', 'YesNo', $ico) -eq 'Yes' }
function Avisa($msg) { [Windows.MessageBox]::Show($win, $msg, 'Windows Debloat') | Out-Null }

#endregion


