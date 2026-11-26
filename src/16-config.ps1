#region config e qualidade de vida
# lembra hardware, perfil, escolhas e tamanho da janela entre uma vez e outra

$arqCfg = "$pasta\config.json"
$global:cfg = $null
try { if (Test-Path $arqCfg) { $global:cfg = [IO.File]::ReadAllText($arqCfg) | ConvertFrom-Json } } catch { $global:cfg = $null }

if ($cfg) {
    if ($cfg.cpu -in 'amd', 'intel') { $global:cpu = $cfg.cpu }
    if ($cfg.gpu -in 'nvidia', 'amd', 'intel') { $global:gpu = $cfg.gpu }
    if ($cfg.perfil -in 'eq', 'comp', 'pers') { $global:perfil = $cfg.perfil }
    # so volta a posicao se ainda cabe na tela (o monitor pode ter sido desligado)
    try {
        $vs = [Windows.SystemParameters]
        if ($cfg.w -ge $win.MinWidth -and $cfg.h -ge $win.MinHeight -and
            $cfg.x -ge ($vs::VirtualScreenLeft - 20) -and $cfg.y -ge ($vs::VirtualScreenTop - 20) -and
            ($cfg.x + 200) -le ($vs::VirtualScreenLeft + $vs::VirtualScreenWidth) -and
            ($cfg.y + 100) -le ($vs::VirtualScreenTop + $vs::VirtualScreenHeight)) {
            $win.WindowStartupLocation = 'Manual'
            $win.Left = $cfg.x; $win.Top = $cfg.y; $win.Width = $cfg.w; $win.Height = $cfg.h
        }
        if ($cfg.max) { $win.WindowState = 'Maximized' }
    } catch {}
}

function Salva-Config {
    $esc = @{}
    if ($global:cfg -and $global:cfg.escolhas) { foreach ($p in $global:cfg.escolhas.PSObject.Properties) { $esc[$p.Name] = [bool]$p.Value } }
    foreach ($t in $tweaks) { if ($t.Check -and (Visivel $t)) { $esc[$t.Id] = [bool]$t.Check.IsChecked } }
    $r = $win.RestoreBounds
    $novo = [ordered]@{
        cpu = $global:cpu; gpu = $global:gpu; perfil = $global:perfil; escolhas = $esc
        x = $(if ($r.IsEmpty) { 0 } else { [int]$r.Left }); y = $(if ($r.IsEmpty) { 0 } else { [int]$r.Top })
        w = $(if ($r.IsEmpty) { 0 } else { [int]$r.Width }); h = $(if ($r.IsEmpty) { 0 } else { [int]$r.Height })
        max = ($win.WindowState -eq 'Maximized')
        reiniciar = $global:reiniciarDesde
    }
    try {
        [IO.File]::WriteAllText($arqCfg, ($novo | ConvertTo-Json -Depth 4), (New-Object Text.UTF8Encoding $false))
        $global:cfg = [IO.File]::ReadAllText($arqCfg) | ConvertFrom-Json
    } catch {}
}

# aviso de reiniciar: guarda a hora do ultimo boot. se o PC nao reiniciou desde que aplicou, continua avisando
$bootAgora = $null
# guarda em ticks (numero) pra nao virar data sozinho quando le o json de volta
try { $bootAgora = 'b' + (Get-CimInstance Win32_OperatingSystem).LastBootUpTime.ToUniversalTime().Ticks } catch {}
$global:reiniciarDesde = $null
if ($cfg -and $cfg.reiniciar -and $bootAgora -and "$($cfg.reiniciar)" -eq $bootAgora) { $global:reiniciarDesde = $bootAgora }
function Precisa-Reiniciar {
    $global:reiniciarDesde = $bootAgora
    $BoxReiniciar.Visibility = 'Visible'
    Salva-Config
}
if ($reiniciarDesde) { $BoxReiniciar.Visibility = 'Visible' }
$LnkReiniciar.Add_MouseLeftButtonUp({
    if ($global:ocupado) { return }
    if (Pergunta "Reiniciar o PC agora?`n`nSalve o que estiver aberto antes. O Windows vai esperar 15 segundos.") {
        Salva-Config
        shutdown.exe /r /t 15 /c "Reiniciando para aplicar as otimizações." | Out-Null
    }
})

# atualizar a aba que esta aberta (F5)
function Atualiza-Tudo {
    if ($global:ocupado) { return }
    if ($PgOpt.Visibility -eq 'Visible' -and $global:optMontado) { $TxtResumo.Text = 'Conferindo...'; Bombeia; Limpa-Caches; Atualiza-Estado }
    elseif ($PgIni.Visibility -eq 'Visible') { Monta-Inicializacao }
    elseif ($PgApps.Visibility -eq 'Visible') { Monta-Apps }
    elseif ($PgInst.Visibility -eq 'Visible') { $global:cacheProgs = $null; Monta-Instalar }
    elseif ($PgDiag.Visibility -eq 'Visible') { Monta-Diagnostico }
}
$LnkStatus.Add_MouseLeftButtonUp({ Atualiza-Tudo })

# log: copiar, abrir pasta, esconder
$LnkCopiarLog.Add_MouseLeftButtonUp({ try { [Windows.Clipboard]::SetText($TxtLog.Text); Log 'log copiado' } catch {} })
$LnkPastaLog.Add_MouseLeftButtonUp({ Start-Process explorer.exe $pasta })
$LnkRecolher.Add_MouseLeftButtonUp({
    if ($TxtLog.Visibility -eq 'Visible') { $TxtLog.Visibility = 'Collapsed'; $LnkRecolher.Text = 'Mostrar log' }
    else { $TxtLog.Visibility = 'Visible'; $LnkRecolher.Text = 'Esconder log' }
})

# atalho na area de trabalho com o icone do programa
$LnkAtalho.Add_MouseLeftButtonUp({
    if ($global:ocupado) { return }
    try {
        $ico = "$pasta\icone.ico"
        [IO.File]::WriteAllBytes($ico, [Convert]::FromBase64String($icoB64))
        $alvo = $(if ($env:SELF) { $env:SELF } else { [Diagnostics.Process]::GetCurrentProcess().MainModule.FileName })
        $lnk = Join-Path ([Environment]::GetFolderPath('Desktop')) 'Windows Debloat.lnk'
        $sh = New-Object -ComObject WScript.Shell
        $a = $sh.CreateShortcut($lnk)
        $a.TargetPath = $alvo
        $a.WorkingDirectory = Split-Path $alvo
        $a.IconLocation = "$ico,0"
        $a.Description = 'Windows Debloat'
        $a.Save()
        Log 'atalho criado na Área de Trabalho'
    } catch { Log "não consegui criar o atalho: $($_.Exception.Message)" }
})

# teclado: Ctrl+1 a Ctrl+7 troca de aba, F5 atualiza
$win.Add_PreviewKeyDown({
    $ordem = 'hw', 'diag', 'opt', 'ini', 'apps', 'inst', 'chk'
    if ([Windows.Input.Keyboard]::Modifiers -eq [Windows.Input.ModifierKeys]::Control) {
        $i = [int]$_.Key - [int][Windows.Input.Key]::D1
        if ($i -ge 0 -and $i -lt $ordem.Count) { Vai $ordem[$i]; $_.Handled = $true }
    } elseif ($_.Key -eq [Windows.Input.Key]::F5) { Atualiza-Tudo; $_.Handled = $true }
})

#endregion


