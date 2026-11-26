#region inicializacao do windows
# o gerenciador de tarefas guarda liga/desliga em StartupApproved. primeiro byte par = ligado, impar = desligado

$APR = 'Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved'

function Ta-Ligado($apr, $nome) {
    $k = Get-Item -LiteralPath $apr -ErrorAction SilentlyContinue
    if ($k -and ($k.GetValueNames() -contains $nome)) {
        $b = $k.GetValue($nome)
        if ($b -and $b.Length) { return -not ($b[0] -band 1) }
    }
    $true
}

function Lista-Inicializacao {
    $r = New-Object System.Collections.ArrayList
    $fontes = @(
        @{ Run = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run';             Apr = "HKCU:\$APR\Run";   Onde = 'Usuário' }
        @{ Run = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run';             Apr = "HKLM:\$APR\Run";   Onde = 'Todos' }
        @{ Run = 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run'; Apr = "HKLM:\$APR\Run32"; Onde = 'Todos' }
    )
    foreach ($f in $fontes) {
        $k = Get-Item -LiteralPath $f.Run -ErrorAction SilentlyContinue
        if (-not $k) { continue }
        foreach ($n in $k.GetValueNames()) {
            if (-not $n) { continue }
            [void]$r.Add([pscustomobject]@{ Nome = $n; Mostra = $n; Cmd = [string]$k.GetValue($n); Apr = $f.Apr; Onde = $f.Onde; Ligado = (Ta-Ligado $f.Apr $n) })
        }
    }
    foreach ($d in @(@{ Dir = [Environment]::GetFolderPath('Startup'); Apr = "HKCU:\$APR\StartupFolder" },
                     @{ Dir = [Environment]::GetFolderPath('CommonStartup'); Apr = "HKLM:\$APR\StartupFolder" })) {
        if (-not $d.Dir -or -not (Test-Path $d.Dir)) { continue }
        Get-ChildItem $d.Dir -File -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne 'desktop.ini' } | ForEach-Object {
            [void]$r.Add([pscustomobject]@{ Nome = $_.Name; Mostra = $_.BaseName; Cmd = $_.FullName; Apr = $d.Apr; Onde = 'Pasta'; Ligado = (Ta-Ligado $d.Apr $_.Name) })
        }
    }
    $r | Sort-Object Mostra
}

function Liga-Inicializacao($item, [bool]$on) {
    $b = New-Object byte[] 12
    $b[0] = $(if ($on) { 2 } else { 3 })
    Set-Reg $item.Apr $item.Nome Binary $b
    $item.Ligado = $on
}

#endregion


