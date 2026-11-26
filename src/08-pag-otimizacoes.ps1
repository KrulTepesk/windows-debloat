#region pagina otimizacoes

$grupos = [ordered]@{ sys = 'WINDOWS E JOGOS'; bloat = 'COISAS INÚTEIS DO WINDOWS'; pratico = 'WINDOWS MAIS PRÁTICO'; cpu = 'PROCESSADOR'; gpu = 'PLACA DE VÍDEO'; net = 'REDE'; clean = 'LIMPEZA'; adv = 'AVANÇADO' }

function Monta-Otimizacoes {
    $ListaOpt.Children.Clear()
    $TxtResumo.Text = 'Conferindo o que já está aplicado...'
    Bombeia
    Limpa-Caches
    foreach ($g in $grupos.Keys) {
        $lista = @($tweaks | Where-Object { $_.Grp -eq $g -and (Visivel $_) })
        if (-not $lista.Count) { continue }

        $tit = $grupos[$g]
        if ($g -eq 'cpu') { $tit += '  ·  ' + $nomeCpu[$global:cpu].ToUpper() }
        if ($g -eq 'gpu') { $tit += '  ·  ' + $nomeGpu[$global:gpu].ToUpper() }
        $h = txt $tit 11 '#6E7787' -negrito
        $h.Margin = $(if ($ListaOpt.Children.Count) { mg 2 18 0 8 } else { mg 2 0 0 8 })
        [void]$ListaOpt.Children.Add($h)

        foreach ($t in $lista) {
            $t.SkipMsg = $null
            if ($t.Skip) { $t.SkipMsg = & $t.Skip }

            $c = cartao
            $grid = linha-grid
            $sp = New-Object Windows.Controls.StackPanel
            $sp.VerticalAlignment = 'Center'
            [void]$sp.Children.Add((txt $t.Title 14 $(if ($t.Warn) { '#FFC46B' } else { '#E7E9EE' })))
            $d = txt $(if ($t.SkipMsg) { $t.SkipMsg } else { $t.Desc }) 12 '#8A93A3' -quebra
            $d.Margin = mg 0 2 12 0
            [void]$sp.Children.Add($d)
            [void]$grid.Children.Add($sp)

            $e = etiqueta '' $null '#8A93A3'
            [Windows.Controls.Grid]::SetColumn($e, 1)
            [void]$grid.Children.Add($e)

            $t.Check = $null
            if (-not $t.Info) {
                $sw = New-Object Windows.Controls.CheckBox
                $sw.Style = $estiloSw
                $sw.VerticalAlignment = 'Center'
                $sw.Margin = mg 16 0 0 0
                $sw.IsChecked = [bool]((No-Perfil $t) -and -not $t.SkipMsg)
                $sw.Add_Click({ $global:perfil = 'pers'; Pinta-Chips; Conta-Selecao })
                $sw.IsEnabled = -not $t.SkipMsg
                [Windows.Controls.Grid]::SetColumn($sw, 2)
                [void]$grid.Children.Add($sw)
                $t.Check = $sw
            }
            $c.Child = $grid
            if ($t.Check) { Linha-Clicavel $c $t.Check }
            $c.ToolTip = O-Que-Muda $t
            [void]$ListaOpt.Children.Add($c)
            $t.Etq = $e; $t.DescTxt = $d
        }
    }
    Pinta-Chips
    Conta-Selecao
    Atualiza-Estado
}

$global:perfil = 'eq'

function No-Perfil($t) {
    switch ($global:perfil) {
        'eq'    { return $t.Pf -eq 'e' }
        'comp'  { return ($t.Pf -eq 'e' -or $t.Pf -eq 'c') }
        default {
            if ($global:cfg -and $global:cfg.escolhas -and $null -ne $global:cfg.escolhas.($t.Id)) { return [bool]$global:cfg.escolhas.($t.Id) }
            return [bool]$t.On
        }
    }
}
function Pinta-Chips {
    foreach ($c in $ChipEq, $ChipComp, $ChipPers) {
        $on = ($c.Tag -eq $global:perfil)
        $c.Background  = cor $(if ($on) { '#16301F' } else { '#00000000' })
        $c.BorderBrush = cor $(if ($on) { '#2FB36D' } else { '#2A313C' })
        $c.Child.Foreground = cor $(if ($on) { '#5FD38A' } else { '#8A93A3' })
    }
}
function Usa-Perfil($p) {
    if ($global:ocupado) { return }
    $global:perfil = $p
    if ($p -ne 'pers') {
        foreach ($t in $tweaks) { if ($t.Check -and $t.Check.IsEnabled -and (Visivel $t)) { $t.Check.IsChecked = No-Perfil $t } }
    }
    Pinta-Chips
    Conta-Selecao
}
foreach ($c in $ChipEq, $ChipComp, $ChipPers) { $c.Add_MouseLeftButtonUp({ Usa-Perfil $this.Tag }) }

function Conta-Selecao {
    $n = @($tweaks | Where-Object { (Visivel $_) -and $_.Check -and $_.Check.IsChecked }).Count
    $BtnAplicar.Content = $(if ($n) { "Aplicar ($n)" } else { 'Aplicar' })
}
function Conta-Apps {
    $n = @($bloat | Where-Object { $_.Sw -and $_.Sw.IsChecked }).Count
    $BtnRemoverApps.Content = $(if ($n) { "Remover selecionados ($n)" } else { 'Remover selecionados' })
}

# texto do "o que muda" que aparece quando para o mouse em cima de uma otimizacao
function O-Que-Muda($t) {
    $l = New-Object System.Collections.ArrayList
    if ($t.Mais) { [void]$l.Add($t.Mais) }
    $itens = @()
    try { $itens = @(Itens $t) } catch {}
    foreach ($e in ($itens | Select-Object -First 8)) {
        if ($e.K -eq 'pwr') { [void]$l.Add("Energia: $($e.G) = $($e.V)") }
        else {
            $cam = "$($e.P)" -replace '^Microsoft\.PowerShell\.Core\\Registry::HKEY_LOCAL_MACHINE', 'HKLM' -replace '^Microsoft\.PowerShell\.Core\\Registry::HKEY_CURRENT_USER', 'HKCU'
            [void]$l.Add("$cam\$($e.N) = $($e.V)")
        }
    }
    if ($itens.Count -gt 8) { [void]$l.Add("... e mais $($itens.Count - 8)") }
    if (-not $l.Count) { return $null }
    $tb = New-Object Windows.Controls.TextBlock
    $tb.TextWrapping = 'Wrap'
    $tb.Text = "O que muda:`n" + ($l -join "`n")
    $tb
}

function Atualiza-Estado {
    $on = 0; $tot = 0
    foreach ($t in @($tweaks | Where-Object { (Visivel $_) -and $_.Etq })) {
        if ($t.Info) {
            try { $r = & $t.Info } catch { $r = @{ Ok = $false; Text = 'Não consegui verificar.' } }
            $t.DescTxt.Text = $r.Text
            if ($r.Ok) { muda-etiqueta $t.Etq 'OK' '#16301F' '#5FD38A' } else { muda-etiqueta $t.Etq 'Atenção' '#3A2F1C' '#FFC46B' }
            continue
        }
        if ($t.SkipMsg) { $t.State = 'na'; muda-etiqueta $t.Etq 'Não se aplica' '#20252E' '#6E7787'; continue }
        $t.State = Estado $t
        switch ($t.State) {
            'on'   { muda-etiqueta $t.Etq 'Aplicado' '#16301F' '#5FD38A'; $on++; $tot++ }
            'meio' { muda-etiqueta $t.Etq 'Parcial' '#3A2F1C' '#FFC46B'; $tot++ }
            'off'  { muda-etiqueta $t.Etq 'Pendente' '#20252E' '#8A93A3'; $tot++ }
            default { muda-etiqueta $t.Etq '' '#00000000' '#00000000' }
        }
    }
    $tipo = $(if ($notebook) { '   ·   notebook' } else { '' })
    $TxtResumo.Text = "$($nomeCpu[$global:cpu]) + $($nomeGpu[$global:gpu])$tipo   ·   $on de $tot já aplicadas"
    $TxtBkp.Text = $(if ($Bkp.Count) { "$($Bkp.Count) valores originais guardados" } else { 'Nada guardado ainda' })
}

function Ponto-Restauracao {
    Log 'criando ponto de restauração, pode demorar um pouco...'
    $sr = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SystemRestore'
    $tinha = Get-Reg $sr 'SystemRestorePointCreationFrequency'
    try { Set-Reg $sr 'SystemRestorePointCreationFrequency' DWord 0 } catch {}
    $j = Start-Job {
        try {
            Enable-ComputerRestore -Drive "$env:SystemDrive\" -ErrorAction SilentlyContinue
            Checkpoint-Computer -Description 'Antes do Windows Debloat' -RestorePointType MODIFY_SETTINGS -ErrorAction Stop
            'ok'
        } catch { $_.Exception.Message }
    }
    while ($j.State -eq 'Running') { Bombeia; Start-Sleep -Milliseconds 40 }
    $r = "$(Receive-Job $j)"; Remove-Job $j -Force
    try { if ($tinha.Exists) { Set-Reg $sr 'SystemRestorePointCreationFrequency' $tinha.Type $tinha.Value } else { Del-Reg $sr 'SystemRestorePointCreationFrequency' } } catch {}
    $global:erroPonto = $r
    if ($r -eq 'ok') { Log 'ponto de restauração criado'; return $true }
    Log "não deu pra criar o ponto de restauração ($r)"
    $false
}

$LnkPendentes.Add_MouseLeftButtonUp({ if ($global:ocupado) { return }; $global:perfil = 'pers'; Pinta-Chips; foreach ($t in $tweaks) { if ($t.Check -and $t.Check.IsEnabled) { $t.Check.IsChecked = ($t.State -ne 'on') -and -not $t.Warn -and -not $t.NoUndo } }; Conta-Selecao })
$LnkNada.Add_MouseLeftButtonUp({ if ($global:ocupado) { return }; $global:perfil = 'pers'; Pinta-Chips; foreach ($t in $tweaks) { if ($t.Check) { $t.Check.IsChecked = $false } }; Conta-Selecao })

$BtnAplicar.Add_Click({
    if ($global:ocupado) { return }
    $sel = @($tweaks | Where-Object { (Visivel $_) -and $_.Check -and $_.Check.IsChecked })
    if (-not $sel.Count) { Avisa 'Liga pelo menos uma otimização.'; return }
    if (@($sel | Where-Object { $_.Warn }).Count) {
        if (-not (Pergunta "Você ligou 'Desligar Integridade de Memória'.`n`nIsso tira uma proteção do Windows contra vírus. Alguns anti-cheat (Valorant, FACEIT) podem reclamar, e em alguns notebooks o login por rosto/digital pode pedir o PIN.`n`nQuer continuar mesmo assim?" 'Warning')) { return }
    }
    Ocupado $true; $Barra.Value = 0
    $antes = Foto
    if ($ChkPonto.IsChecked -and -not (Ponto-Restauracao)) {
        $msg = "Não consegui criar o ponto de restauração do Windows.`n($erroPonto)`n`nO backup do próprio programa continua funcionando, mas sem o ponto você não tem como voltar pelo Windows se algo der muito errado.`n`nAplicar mesmo assim?"
        if (-not (Pergunta $msg 'Warning')) { Log 'cancelado, nada foi mudado'; Ocupado $false; return }
    }
    $i = 0
    foreach ($t in $sel) {
        $i++
        try { Aplica $t; Log "ok     $($t.Title)" } catch { Log "erro   $($t.Title): $($_.Exception.Message)" }
        $Barra.Value = [math]::Round($i / $sel.Count * 100)
        Bombeia
    }
    Limpa-Caches
    Atualiza-Estado
    Relatorio 'Otimização aplicada' $antes
    Precisa-Reiniciar
    Log 'pronto. reinicia o PC pra tudo pegar.'
    Ocupado $false
    if (Pergunta "Terminei. Quer reiniciar o PC agora?`n`nSalve o que estiver aberto antes. O Windows vai esperar 15 segundos.") {
        Salva-Config
        shutdown.exe /r /t 15 /c "Reiniciando para aplicar as otimizações." | Out-Null
    }
})

$BtnDesfazer.Add_Click({
    if ($global:ocupado) { return }
    # pega tambem as que nao estao na tela (ex: trocou de placa de video depois de aplicar)
    $lst = @($tweaks | Where-Object { -not $_.NoUndo -and -not $_.Info -and ((Tem-Backup $_) -or $_.State -eq 'on' -or $_.State -eq 'meio') })
    if (-not $lst.Count) { Avisa 'Não tem nada pra restaurar.'; return }
    if (-not (Pergunta "Voltar $($lst.Count) ajuste(s) para como estavam antes?" 'Warning')) { return }
    [array]::Reverse($lst)    # desfaz de tras pra frente, o plano de energia por ultimo
    Ocupado $true; $Barra.Value = 0
    $antes = Foto
    $i = 0
    foreach ($t in $lst) {
        $i++
        try {
            switch (Desfaz $t) {
                'padrao' { Log "voltou $($t.Title) (sem backup, usei o padrão do Windows)" }
                'pulado' { Log "pulei $($t.Title): sem backup, e não é seguro adivinhar como estava" }
                default  { Log "voltou $($t.Title)" }
            }
        } catch { Log "erro   $($t.Title): $($_.Exception.Message)" }
        $Barra.Value = [math]::Round($i / $lst.Count * 100)
        Bombeia
    }
    Limpa-Caches
    Atualiza-Estado
    Relatorio 'Ajustes restaurados' $antes
    Precisa-Reiniciar
    Log 'tudo restaurado. reinicia o PC.'
    Ocupado $false
})

#endregion


