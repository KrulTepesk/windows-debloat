#region navegacao e inicio

$paginas = @{ hw = $PgHw; diag = $PgDiag; opt = $PgOpt; ini = $PgIni; apps = $PgApps; inst = $PgInst; chk = $PgChk }
$navs    = @{ hw = $NavHw; diag = $NavDiag; opt = $NavOpt; ini = $NavIni; apps = $NavApps; inst = $NavInst; chk = $NavChk }

function Vai($p) {
    if ($global:ocupado) { return }
    foreach ($k in $paginas.Keys) {
        $on = ($k -eq $p)
        $paginas[$k].Visibility = $(if ($on) { 'Visible' } else { 'Collapsed' })
        $navs[$k].Background = cor $(if ($on) { '#1C212B' } else { '#00000000' })
        foreach ($tb in $navs[$k].Child.Children) { $tb.Foreground = cor $(if ($on) { '#FFFFFF' } else { '#8A93A3' }) }
    }
    if ($p -eq 'opt') {
        # so remonta se trocou o hardware. senao so atualiza os status e mantem o que voce marcou
        $hw = "$($global:cpu)|$($global:gpu)"
        if ($global:optMontado -ne $hw) { Monta-Otimizacoes; $global:optMontado = $hw }
    }
    if ($p -eq 'chk') { Monta-Checklist }
    if ($p -eq 'ini' -and $ListaIni.Children.Count -eq 0) { Monta-Inicializacao }
    if ($p -eq 'apps' -and $ListaApps.Children.Count -eq 0) { Monta-Apps }
    if ($p -eq 'inst' -and $ListaInst.Children.Count -eq 0) { Monta-Instalar }
    if ($p -eq 'diag' -and $ListaDiag.Children.Count -eq 0) { Monta-Diagnostico }
}

foreach ($n in $navs.Values) { $n.Add_MouseLeftButtonUp({ Vai $this.Tag }) }
$BtnContinuar.Add_Click({ Log "hardware: $($nomeCpu[$global:cpu]) + $($nomeGpu[$global:gpu])"; Vai 'opt'; Salva-Config })
$BtnMin.Add_Click({ $win.WindowState = 'Minimized' })
$BtnFechar.Add_Click({ $win.Close() })
$win.Add_Closing({
    if ($global:ocupado) { $_.Cancel = $true; Avisa 'Espera terminar. Fechar no meio pode deixar algum ajuste pela metade.'; return }
    Salva-Config
})

# painel "seu pc" da lateral
$TxtVersao.Text = "v$versao"
$TxtPcTipo.Text = $(if ($notebook) { 'Notebook' } else { 'Desktop' })
$TxtPcCpu.Text = $cpuNome
$gp = $placas | Sort-Object { $_.Name -notmatch 'NVIDIA|GeForce|Radeon RX|Arc' } | Select-Object -First 1
$TxtPcGpu.Text = $gp.Name
$TxtPcRam.Text = "$ramGB GB $ddr  ·  $ramMT MT/s"
$minimo = $(if ($ddr -eq 'DDR5') { 5200 } elseif ($ddr -eq 'DDR4') { 3000 } else { 0 })
if ($minimo -and $ramMT -and $ramMT -lt $minimo) {
    $TxtPcRamAviso.Text = 'RAM abaixo do perfil. O XMP/EXPO parece desligado na BIOS.'
    $TxtPcRamAviso.Foreground = cor '#FFC46B'
} elseif ($minimo) {
    $TxtPcRamAviso.Text = 'Perfil de memória ativo'
    $TxtPcRamAviso.Foreground = cor '#5FD38A'
}

Carrega-Backup
Monta-Cartoes $GridCpu 'cpu'
Monta-Cartoes $GridGpu 'gpu'
Pinta-Cartoes
Vai 'hw'
$TxtBkp.Text = $(if ($Bkp.Count) { "$($Bkp.Count) valores originais guardados" } else { 'Nada guardado ainda' })
$win.Add_ContentRendered({
    if ($cfg -and $cfg.cpu) {
        Log "pronto. hardware salvo: $($nomeCpu[$global:cpu]) + $($nomeGpu[$global:gpu]) (dá pra trocar na aba Hardware)"
        Vai 'opt'
    } else { Log 'pronto. confere o hardware e clica em Continuar.' }
    if ($avisoBkp) { Log $avisoBkp; Avisa $avisoBkp }
    if ($notebook) { Log 'notebook detectado: os ajustes que acabam com a bateria ficaram de fora' }
    Checa-Versao
})
# qualquer erro que escapar dentro de um clique cai aqui em vez de fechar o programa
$win.Dispatcher.Add_UnhandledException({
    $_.Handled = $true
    try { Log "erro inesperado: $($_.Exception.Message)" } catch {}
    if ($global:ocupado) { Ocupado $false; $Barra.Value = 0 }
})

[void]$win.ShowDialog()

#endregion
