#region pagina inicializacao

function Monta-Inicializacao {
    $ListaIni.Children.Clear()
    $itens = @(Lista-Inicializacao)
    if (-not $itens.Count) { [void]$ListaIni.Children.Add((txt 'Nenhum programa abrindo com o Windows. Limpinho.' 13 '#8A93A3')) }
    foreach ($it in $itens) {
        $c = cartao
        $g = linha-grid
        $sp = New-Object Windows.Controls.StackPanel
        [void]$sp.Children.Add((txt $it.Mostra 14))
        $cmd = $it.Cmd; if ($cmd.Length -gt 95) { $cmd = $cmd.Substring(0, 92) + '...' }
        $tc = txt $cmd 11.5 '#5F6878'; $tc.TextTrimming = 'CharacterEllipsis'; $tc.Margin = mg 0 2 12 0
        [void]$sp.Children.Add($tc)
        [void]$g.Children.Add($sp)

        $e = $(if ($it.Mostra -match 'SecurityHealth|RtkAud|Realtek|Defender') { etiqueta 'Melhor manter' '#3A2F1C' '#FFC46B' } else { etiqueta $it.Onde '#20252E' '#8A93A3' })
        [Windows.Controls.Grid]::SetColumn($e, 1); [void]$g.Children.Add($e)

        $sw = New-Object Windows.Controls.CheckBox
        $sw.Style = $estiloSw; $sw.VerticalAlignment = 'Center'; $sw.Margin = mg 16 0 0 0
        $sw.IsChecked = $it.Ligado; $sw.Tag = $it
        $sw.Add_Click({
            $x = $this.Tag; $on = [bool]$this.IsChecked
            try {
                Liga-Inicializacao $x $on
                Log $(if ($on) { "$($x.Mostra) volta a abrir com o Windows" } else { "$($x.Mostra) não abre mais com o Windows" })
            } catch { $this.IsChecked = -not $on; Log "erro   $($x.Mostra): $($_.Exception.Message)" }
            Resumo-Inicializacao
        })
        [Windows.Controls.Grid]::SetColumn($sw, 2); [void]$g.Children.Add($sw)
        $c.Child = $g
        Linha-Clicavel $c $sw
        [void]$ListaIni.Children.Add($c)
    }
    Resumo-Inicializacao
}
function Resumo-Inicializacao {
    $sws = @($ListaIni.Children | ForEach-Object { if ($_.Child) { $_.Child.Children } } | Where-Object { $_ -is [Windows.Controls.CheckBox] })
    $on = @($sws | Where-Object { $_.IsChecked }).Count
    $TxtResumoIni.Text = "$on de $($sws.Count) programas abrem junto com o Windows. Desligar aqui é igual ao Gerenciador de Tarefas, dá pra religar quando quiser."
}
$LnkAtualizar.Add_MouseLeftButtonUp({ if ($global:ocupado) { return }; Monta-Inicializacao; Log 'lista de inicialização atualizada' })

#endregion


