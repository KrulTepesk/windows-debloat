#region pagina diagnostico
# confere sozinho o que a aba Checklist so lista. aqui NADA e alterado, so lido

# ler os monitores direto do Windows (taxa atual, maxima e em qual placa cada um esta ligado)
$codTela = @'
using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;

public static class DebloatTela {
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    public struct DISPLAY_DEVICE {
        public int cb;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)]  public string DeviceName;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)] public string DeviceString;
        public int StateFlags;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)] public string DeviceID;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)] public string DeviceKey;
    }

    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    public struct DEVMODE {
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string dmDeviceName;
        public short dmSpecVersion; public short dmDriverVersion; public short dmSize; public short dmDriverExtra;
        public int dmFields; public int dmPositionX; public int dmPositionY; public int dmDisplayOrientation; public int dmDisplayFixedOutput;
        public short dmColor; public short dmDuplex; public short dmYResolution; public short dmTTOption; public short dmCollate;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string dmFormName;
        public short dmLogPixels; public int dmBitsPerPel; public int dmPelsWidth; public int dmPelsHeight;
        public int dmDisplayFlags; public int dmDisplayFrequency; public int dmICMMethod; public int dmICMIntent;
        public int dmMediaType; public int dmDitherType; public int dmReserved1; public int dmReserved2;
        public int dmPanningWidth; public int dmPanningHeight;
    }

    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    static extern bool EnumDisplayDevices(string dev, uint i, ref DISPLAY_DEVICE dd, uint flags);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    static extern bool EnumDisplaySettings(string dev, int modo, ref DEVMODE dm);

    // nome do monitor | placa | largura | altura | hz atual | hz maximo nessa resolucao
    public static List<string[]> Monitores() {
        var r = new List<string[]>();
        for (uint i = 0; i < 32; i++) {
            var a = new DISPLAY_DEVICE(); a.cb = Marshal.SizeOf(a);
            if (!EnumDisplayDevices(null, i, ref a, 0)) break;
            if ((a.StateFlags & 1) == 0) continue;            // nao esta na area de trabalho
            var m = new DEVMODE(); m.dmSize = (short)Marshal.SizeOf(m);
            if (!EnumDisplaySettings(a.DeviceName, -1, ref m)) continue;
            int w = m.dmPelsWidth, h = m.dmPelsHeight, hz = m.dmDisplayFrequency, max = hz;
            for (int k = 0; k < 2000; k++) {
                var x = new DEVMODE(); x.dmSize = (short)Marshal.SizeOf(x);
                if (!EnumDisplaySettings(a.DeviceName, k, ref x)) break;
                if (x.dmPelsWidth == w && x.dmPelsHeight == h && x.dmDisplayFrequency > max) max = x.dmDisplayFrequency;
            }
            var mon = new DISPLAY_DEVICE(); mon.cb = Marshal.SizeOf(mon);
            string nome = EnumDisplayDevices(a.DeviceName, 0, ref mon, 0) && !string.IsNullOrEmpty(mon.DeviceString) ? mon.DeviceString : a.DeviceName;
            r.Add(new string[] { nome, a.DeviceString, w.ToString(), h.ToString(), hz.ToString(), max.ToString() });
        }
        return r;
    }
}
'@

$rxDedicada  = 'NVIDIA|GeForce|Radeon RX|Radeon Pro|Arc'
$rxIntegrada = 'Radeon\(TM\) Graphics|Radeon Graphics|Vega|UHD|Iris|HD Graphics'

# cada checagem devolve um ou mais itens: Nivel (ruim, aviso, ok, info), Titulo, Texto e,
# se tiver, um botao: Url (abre link/configuracao) ou Aba (vai pra outra aba do programa)
function Diag($nivel, $titulo, $texto, $rotulo = $null, $url = $null, $aba = $null) {
    @{ Nivel = $nivel; Titulo = $titulo; Texto = $texto; Rotulo = $rotulo; Url = $url; Aba = $aba }
}

$checagens = @(

    # monitores: taxa de atualizacao e em qual placa estao ligados
    {
        if (-not ('DebloatTela' -as [type])) { Add-Type -TypeDefinition $codTela -ErrorAction Stop }
        $mons = @([DebloatTela]::Monitores())
        if (-not $mons.Count) { return (Diag 'info' 'Monitores' 'Não consegui ler os monitores (acesso remoto ou driver de vídeo genérico).') }
        $dedicada = $placas | Where-Object { $_.Name -match $rxDedicada } | Select-Object -First 1
        foreach ($m in $mons) {
            $nome = $m[0]; $placa = $m[1]; $res = "$($m[2])x$($m[3])"; $hz = [int]$m[4]; $max = [int]$m[5]
            if ($max -gt $hz) {
                Diag 'ruim' "$nome está a $hz Hz, mas aceita $max Hz" "Você está jogando com bem menos quadros por segundo do que o monitor mostra. Configurações > Sistema > Tela > Configurações de vídeo avançadas > escolha $max Hz." 'Abrir configurações' 'ms-settings:display-advanced'
            } else {
                Diag 'ok' "$nome a $hz Hz" "$res, já está na taxa máxima que o monitor aceita."
            }
            # em notebook o monitor no video integrado e normal (o Windows passa o jogo pra placa dedicada sozinho)
            if (-not $notebook -and $dedicada -and $placa -match $rxIntegrada -and $placa -notmatch $rxDedicada) {
                Diag 'ruim' "$nome está ligado na placa-mãe" "O cabo está na saída de vídeo da placa-mãe ($placa). Ligue na $($dedicada.Name), senão o jogo pode rodar no vídeo integrado, bem mais fraco."
            }
        }
    }

    # Resizable BAR
    {
        $nv = $placas | Where-Object { $_.Name -match 'NVIDIA|GeForce' } | Select-Object -First 1
        if ($nv) {
            $smi = @("$env:SystemRoot\System32\nvidia-smi.exe", "$env:ProgramFiles\NVIDIA Corporation\NVSMI\nvidia-smi.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
            if (-not $smi) { return (Diag 'info' 'Resizable BAR' 'Não achei o nvidia-smi pra conferir. Veja no Painel de Controle NVIDIA > Informações do sistema.') }
            $txt = (& $smi -q -d MEMORY 2>$null) -join "`n"
            if ($txt -match '(?s)BAR1 Memory Usage\s*\n\s*Total\s*:\s*(\d+)\s*MiB') {
                $mb = [int]$matches[1]
                if ($mb -gt 256) { return (Diag 'ok' 'Resizable BAR ligado' "A $($nv.Name) enxerga toda a memória de vídeo de uma vez ($mb MB).") }
                if ($nv.Name -match 'GTX|GT \d') { return (Diag 'info' 'Resizable BAR' "A $($nv.Name) não tem suporte a Resizable BAR. Só as RTX 30 em diante.") }
                return (Diag 'ruim' 'Resizable BAR desligado' 'Ligue na BIOS: Above 4G Decoding e Re-Size BAR Support (às vezes precisa desligar o CSM). Dá até 10% de FPS em vários jogos.' 'Ver checklist' $null 'chk')
            }
            return (Diag 'info' 'Resizable BAR' 'Não consegui ler pelo driver da NVIDIA.')
        }
        if ($placas | Where-Object { $_.Name -match 'Radeon RX' }) {
            return (Diag 'info' 'Resizable BAR (Smart Access Memory)' 'Confira no AMD Software > Desempenho > Ajustes se o Smart Access Memory está ligado.')
        }
        if ($placas | Where-Object { $_.Name -match 'Arc' }) {
            return (Diag 'info' 'Resizable BAR' 'Na Intel Arc ele é obrigatório. Confira no Intel Graphics Software se aparece como ativo.')
        }
    }

    # memoria: perfil XMP/EXPO e canal duplo
    {
        $min = $(if ($ddr -eq 'DDR5') { 5200 } elseif ($ddr -eq 'DDR4') { 3000 } else { 0 })
        if ($min -and $ramMT) {
            if ($ramMT -lt $min) { Diag 'ruim' "Memória a $ramMT MT/s" "Parece que o XMP/EXPO está desligado na BIOS. A RAM está rodando abaixo da velocidade dela." 'Ver checklist' $null 'chk' }
            else { Diag 'ok' "Memória a $ramMT MT/s" "$ramGB GB $ddr com o perfil de velocidade ativo." }
        }
        $pentes = $mem.Count
        if ($pentes -eq 1 -and -not $notebook) { Diag 'aviso' 'Só 1 pente de memória' 'Com um pente só a memória roda em canal simples. Com dois pentes iguais o FPS sobe bastante, principalmente em vídeo integrado e jogos de CPU.' }
        elseif ($pentes -eq 3) { Diag 'aviso' '3 pentes de memória' 'O ideal é 2 ou 4 pentes iguais. Com 3, parte da memória pode rodar em canal simples.' }
        elseif ($pentes -ge 2) { Diag 'ok' "$pentes pentes de memória" 'Rodando em canal duplo.' }
    }

    # disco do windows: espaco livre e se e SSD
    {
        $c = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='$env:SystemDrive'" -ErrorAction SilentlyContinue
        if ($c -and $c.Size) {
            $livre = [math]::Round($c.FreeSpace / 1GB); $pct = [math]::Round($c.FreeSpace / $c.Size * 100)
            if ($pct -lt 10 -or $livre -lt 15) { Diag 'ruim' "Disco $env:SystemDrive quase cheio" "Só $livre GB livres ($pct%). Com o disco cheio o Windows trava e os jogos engasgam. Deixe pelo menos 15%." 'Liberar espaço' 'ms-settings:storagesense' }
            elseif ($pct -lt 20) { Diag 'aviso' "Disco $env:SystemDrive com pouco espaço" "$livre GB livres ($pct%). Bom manter acima de 20%." 'Liberar espaço' 'ms-settings:storagesense' }
            else { Diag 'ok' "Disco $env:SystemDrive com espaço" "$livre GB livres ($pct%)." }
        }
        try {
            $num = (Get-Partition -DriveLetter $env:SystemDrive.TrimEnd(':') -ErrorAction Stop).DiskNumber
            $fis = Get-PhysicalDisk -ErrorAction Stop | Where-Object { "$($_.DeviceId)" -eq "$num" } | Select-Object -First 1
            if ($fis.MediaType -eq 'HDD') { Diag 'aviso' 'Windows instalado num HD' 'Um SSD deixa o Windows e o carregamento dos jogos várias vezes mais rápidos. É o upgrade que mais se sente no dia a dia.' }
            elseif ($fis.MediaType -eq 'SSD') { Diag 'ok' $(if ("$($fis.BusType)" -eq 'NVMe') { 'Windows num SSD NVMe' } else { 'Windows num SSD' }) "$($fis.FriendlyName)" }
        } catch {}
    }

    # driver da placa de video (mesma conferencia da aba Otimizacoes)
    {
        $t = $tweaks | Where-Object { $_.Id -eq 'driver' } | Select-Object -First 1
        $r = & $t.Info
        $site = @{ nvidia = 'https://www.nvidia.com/Download/index.aspx'; amd = 'https://www.amd.com/en/support'; intel = 'https://www.intel.com/content/www/us/en/support/detect.html' }[$global:gpu]
        if ($r.Ok) { Diag 'ok' 'Driver da placa de vídeo' $r.Text }
        else { Diag 'aviso' 'Driver da placa de vídeo' $r.Text 'Baixar driver' $site }
    }

    # plano de energia em economia num desktop
    {
        if (-not $notebook -and (Plano-Atual) -eq 'a1841308-3541-4fab-bc81-f71556f20b4a') {
            Diag 'ruim' 'Plano de energia em Economia' 'O processador está limitado pra gastar menos energia. Num desktop isso só tira desempenho.' 'Ir pras otimizações' $null 'opt'
        }
    }

    # programas abrindo junto com o windows
    {
        $n = @(Lista-Inicializacao | Where-Object { $_.Ligado }).Count
        if ($n -gt 8) { Diag 'aviso' "$n programas abrem com o Windows" 'Cada um come memória e CPU desde que o PC liga. Desligue os que não precisa.' 'Ver inicialização' $null 'ini' }
        else { Diag 'ok' "$n programas abrem com o Windows" 'Quantidade tranquila.' }
    }

    # atualizacao esperando reiniciar e tempo ligado
    {
        if (Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired') {
            Diag 'aviso' 'Atualização esperando reiniciar' 'O Windows Update instalou algo e precisa reiniciar pra terminar. Até lá ele pode ficar trabalhando em segundo plano.'
        }
        try {
            $dias = [int]((Get-Date) - (Get-CimInstance Win32_OperatingSystem).LastBootUpTime).TotalDays
            if ($dias -ge 7) { Diag 'aviso' "PC ligado há $dias dias sem reiniciar" 'Reiniciar limpa a memória e termina atualizações. Com a inicialização rápida do Windows, desligar e ligar não conta como reiniciar.' }
        } catch {}
    }
)

$ordemNivel = @{ ruim = 0; aviso = 1; ok = 2; info = 3 }
$visualNivel = @{
    ruim  = @('Problema', '#3A1E22', '#FF8A8A')
    aviso = @('Atenção', '#3A2F1C', '#FFC46B')
    ok    = @('OK', '#16301F', '#5FD38A')
    info  = @('Info', '#20252E', '#8A93A3')
}

function Monta-Diagnostico {
    if ($global:ocupado) { return }
    $ListaDiag.Children.Clear()
    $TxtResumoDiag.Text = 'Conferindo seu PC...'
    Bombeia

    $itens = New-Object System.Collections.ArrayList
    foreach ($chk in $checagens) {
        try { foreach ($r in @(& $chk)) { if ($r -is [hashtable]) { [void]$itens.Add($r) } } }
        catch { [void]$itens.Add((Diag 'info' 'Uma das conferências falhou' $_.Exception.Message)) }
        Bombeia
    }

    $cont = @{ ruim = 0; aviso = 0; ok = 0; info = 0 }
    foreach ($r in ($itens | Sort-Object { $ordemNivel[$_.Nivel] })) {
        $cont[$r.Nivel]++
        $v = $visualNivel[$r.Nivel]
        $c = cartao
        if ($r.Nivel -eq 'ruim') { $c.BorderBrush = cor '#4A2A2E' }
        $g = linha-grid
        $sp = New-Object Windows.Controls.StackPanel
        $sp.VerticalAlignment = 'Center'
        [void]$sp.Children.Add((txt $r.Titulo 14))
        $d = txt $r.Texto 11.5 '#8A93A3' -quebra; $d.Margin = mg 0 2 12 0
        [void]$sp.Children.Add($d)
        [void]$g.Children.Add($sp)
        $e = etiqueta $v[0] $v[1] $v[2]; [Windows.Controls.Grid]::SetColumn($e, 1); [void]$g.Children.Add($e)
        if ($r.Rotulo) {
            $bt = New-Object Windows.Controls.Button
            $bt.Content = $r.Rotulo; $bt.Padding = mg 14 6 14 6; $bt.Margin = mg 12 0 0 0; $bt.VerticalAlignment = 'Center'
            $bt.Tag = $r
            $bt.Add_Click({ $x = $this.Tag; if ($x.Aba) { Vai $x.Aba } elseif ($x.Url) { Start-Process $x.Url } })
            [Windows.Controls.Grid]::SetColumn($bt, 2); [void]$g.Children.Add($bt)
        }
        $c.Child = $g
        [void]$ListaDiag.Children.Add($c)
    }

    $partes = @()
    if ($cont.ruim)  { $partes += "$($cont.ruim) problema(s)" }
    if ($cont.aviso) { $partes += "$($cont.aviso) aviso(s)" }
    $partes += "$($cont.ok) tudo certo"
    $TxtResumoDiag.Text = "Só leitura, nada é alterado aqui.   ·   " + ($partes -join '  ·  ')
    Log "diagnóstico: $($partes -join ', ')"
}
$LnkDiagDeNovo.Add_MouseLeftButtonUp({ Monta-Diagnostico })

#endregion

