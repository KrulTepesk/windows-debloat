#region relatorio

function Foto {
    $f = @{}
    foreach ($t in @($tweaks | Where-Object { (Visivel $_) -and -not $_.Info })) {
        $pula = $(if ($t.Skip) { & $t.Skip } else { $null })
        $f[$t.Id] = $(if ($pula) { 'na' } else { Estado $t })
    }
    $f
}

function Relatorio($titulo, $antes) {
    $agora = Foto
    $nome = @{ on = 'Aplicado'; off = 'Pendente'; meio = 'Parcial'; na = 'Não se aplica' }
    $cls  = @{ on = 'ok'; off = 'pend'; meio = 'at'; na = 'na' }
    $h = { param($x) [Net.WebUtility]::HtmlEncode([string]$x) }

    $linhas = New-Object System.Text.StringBuilder
    $mudou = 0
    foreach ($g in $grupos.Keys) {
        $lista = @($tweaks | Where-Object { $_.Grp -eq $g -and (Visivel $_) })
        if (-not $lista.Count) { continue }
        [void]$linhas.Append("<tr class='grp'><td colspan='3'>$(& $h $grupos[$g])</td></tr>")
        foreach ($t in $lista) {
            if ($t.Info) {
                try { $r = & $t.Info } catch { $r = @{ Ok = $false; Text = 'Não consegui verificar' } }
                $c = $(if ($r.Ok) { 'ok' } else { 'at' }); $tx = $(if ($r.Ok) { 'OK' } else { 'Atenção' })
                [void]$linhas.Append("<tr><td>$(& $h $t.Title)<small>$(& $h $r.Text)</small></td><td></td><td><span class='$c'>$tx</span></td></tr>")
                continue
            }
            $d = $agora[$t.Id]; if (-not $d) { $d = 'na' }
            if ($d -eq 'na' -and $t.NoUndo) { continue }
            $a = $(if ($antes -and $antes[$t.Id]) { $antes[$t.Id] } else { 'na' })
            $troca = ($antes -and $a -ne $d)
            if ($troca) { $mudou++ }
            $colA = $(if ($antes) { "<span class='$($cls[$a])'>$($nome[$a])</span>" } else { '' })
            $marca = $(if ($troca) { " class='mudou'" } else { '' })
            [void]$linhas.Append("<tr$marca><td>$(& $h $t.Title)</td><td>$colA</td><td><span class='$($cls[$d])'>$($nome[$d])</span></td></tr>")
        }
    }

    $cab = $(if ($antes) { '<th>Antes</th><th>Depois</th>' } else { '<th></th><th>Agora</th>' })
    $resumo = $(if ($antes) { "$mudou ajuste(s) mudaram" } else { 'Foto do estado atual' })
    $tipo = $(if ($notebook) { 'Notebook' } else { 'Desktop' })
    $html = @"
<!DOCTYPE html><html lang="pt-BR"><head><meta charset="utf-8"><title>Relatório - Windows Debloat</title>
<style>
body{background:#0E1014;color:#E7E9EE;font:14px 'Segoe UI',sans-serif;margin:0;padding:40px}
.box{max-width:820px;margin:auto}
h1{font-size:26px;margin:0 0 4px}.sub{color:#8A93A3;margin:0 0 24px}
.hw{display:grid;grid-template-columns:1fr 1fr;gap:10px;margin-bottom:24px}
.hw div{background:#161A21;border:1px solid #1E232C;border-radius:10px;padding:12px 14px}
.hw b{display:block;font-size:11px;color:#6E7787;font-weight:600;margin-bottom:3px}
table{width:100%;border-collapse:collapse;background:#161A21;border:1px solid #1E232C;border-radius:10px;overflow:hidden}
th{text-align:left;font-size:11px;color:#6E7787;padding:10px 14px;border-bottom:1px solid #1E232C}
td{padding:10px 14px;border-bottom:1px solid #1A1E25;vertical-align:top}
td small{display:block;color:#8A93A3;font-size:12px;margin-top:2px}
tr.grp td{font-size:11px;color:#6E7787;font-weight:600;background:#12151B}
tr.mudou td:first-child{border-left:3px solid #2FB36D}
span{font-size:12px;padding:2px 8px;border-radius:6px;white-space:nowrap}
.ok{background:#16301F;color:#5FD38A}.pend{background:#20252E;color:#8A93A3}.at{background:#3A2F1C;color:#FFC46B}.na{color:#5A6271}
.rod{color:#5A6271;font-size:12px;margin-top:18px}
</style></head><body><div class="box">
<h1>$(& $h $titulo)</h1><p class="sub">$(Get-Date -Format 'dd/MM/yyyy HH:mm')  ·  $resumo</p>
<div class="hw">
<div><b>PROCESSADOR</b>$(& $h $cpuNome)</div>
<div><b>PLACA DE VÍDEO</b>$(& $h (Placa $global:gpu).Name)</div>
<div><b>MEMÓRIA</b>$ramGB GB $ddr · $ramMT MT/s</div>
<div><b>TIPO</b>$tipo · $(& $h $nomeCpu[$global:cpu]) + $(& $h $nomeGpu[$global:gpu])</div>
</div>
<table><tr><th>Ajuste</th>$cab</tr>$($linhas.ToString())</table>
<p class="rod">Windows Debloat $versao  ·  backup em $(& $h $pasta)</p>
</div></body></html>
"@
    $dir = "$pasta\relatorios"
    if (-not (Test-Path $dir)) { New-Item $dir -ItemType Directory -Force | Out-Null }
    $arq = "$dir\relatorio-$(Get-Date -Format yyyyMMdd-HHmmss).html"
    try {
        [IO.File]::WriteAllText($arq, $html, (New-Object Text.UTF8Encoding $true))
        Log "relatório salvo em $arq"
        Start-Process $arq -ErrorAction Stop
    } catch { Log "não consegui abrir o relatório: $($_.Exception.Message)" }
}

$LnkRelatorio.Add_MouseLeftButtonUp({ if ($global:ocupado) { return }; Relatorio 'Estado atual do PC' $null })

#endregion


