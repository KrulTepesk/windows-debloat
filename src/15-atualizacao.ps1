#region atualizacao

function Checa-Versao {
    if (-not $urlVersao) { return }
    $global:jobVer = Start-Job -ArgumentList $urlVersao -ScriptBlock {
        param($u)
        try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; (Invoke-WebRequest $u -UseBasicParsing -TimeoutSec 6).Content.Trim() } catch { '' }
    }
    $global:timerVer = New-Object Windows.Threading.DispatcherTimer
    $timerVer.Interval = [TimeSpan]::FromMilliseconds(500)
    $timerVer.Add_Tick({
        if ($jobVer.State -eq 'Running') { return }
        $timerVer.Stop()
        $r = "$(Receive-Job $jobVer)"; Remove-Job $jobVer -Force
        $partes = $r.Split('|')
        try {
            if ($partes.Count -ge 2 -and [version]$partes[0].Trim() -gt [version]$versao) {
                $global:linkNova = $partes[1].Trim()
                $TxtUpdate.Text = "Versão $($partes[0].Trim()) disponível"
                $BoxUpdate.Visibility = 'Visible'
                Log "tem versão nova: $($partes[0].Trim())"
            }
        } catch {}
    })
    $timerVer.Start()
}
$LnkBaixar.Add_MouseLeftButtonUp({ if ($linkNova) { Start-Process $linkNova } })

#endregion


