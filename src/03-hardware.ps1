#region deteccao do hardware

$proc    = Get-CimInstance Win32_Processor | Select-Object -First 1
$cpuNome = ($proc.Name -replace '\s+', ' ').Trim()
$cpuAchado = $(if ($proc.Manufacturer -match 'AMD') { 'amd' } elseif ($proc.Manufacturer -match 'Intel') { 'intel' } else { $null })

# 7900X3D / 7950X3D / 9900X3D / 9950X3D -> dois CCDs, precisam do core parking da AMD
$x3dDuplo = $cpuNome -match '[79]9[05]0X3D'
$intel1314 = $cpuNome -match '1[34]th Gen'

$microcode = $null
try {
    $b = (Get-ItemProperty 'HKLM:\HARDWARE\DESCRIPTION\System\CentralProcessor\0' -ErrorAction Stop).'Update Revision'
    if ($b -and $b.Length -ge 8) { $microcode = [BitConverter]::ToUInt32($b, 4) }
} catch {}

$placas = @(Get-CimInstance Win32_VideoController)
$rxGpu = @{ nvidia = 'NVIDIA|GeForce'; amd = 'AMD|Radeon'; intel = 'Intel' }
function Placa($fab) { $placas | Where-Object { $_.Name -match $rxGpu[$fab] } | Sort-Object { $_.Name -notmatch 'RTX|GTX|RX |Arc' } | Select-Object -First 1 }

# prioridade: placa dedicada primeiro, integrada por ultimo
$gpuAchado = $null
if     ($placas | Where-Object { $_.Name -match 'NVIDIA|GeForce' })     { $gpuAchado = 'nvidia' }
elseif ($placas | Where-Object { $_.Name -match 'Radeon (RX|Pro)' })    { $gpuAchado = 'amd' }
elseif ($placas | Where-Object { $_.Name -match 'Intel.*Arc' })         { $gpuAchado = 'intel' }
elseif ($placas | Where-Object { $_.Name -match 'AMD|Radeon' })         { $gpuAchado = 'amd' }
elseif ($placas | Where-Object { $_.Name -match 'Intel' })              { $gpuAchado = 'intel' }

$global:cpu = $(if ($cpuAchado) { $cpuAchado } else { 'amd' })
$global:gpu = $(if ($gpuAchado) { $gpuAchado } else { 'nvidia' })

# tem bateria = notebook. ai nao da pra sair desligando economia de energia
$bateria = [bool](Get-CimInstance Win32_Battery -ErrorAction SilentlyContinue)
$chassi  = @((Get-CimInstance Win32_SystemEnclosure -ErrorAction SilentlyContinue).ChassisTypes)
$ehNote  = [bool]($chassi | Where-Object { $_ -in 8, 9, 10, 11, 12, 14, 18, 21, 30, 31, 32 })
$ehDesk  = [bool]($chassi | Where-Object { $_ -in 3, 4, 5, 6, 7, 13, 15, 16, 35, 36 })
$notebook = $ehNote -or ($bateria -and -not $ehDesk)

$mem   = @(Get-CimInstance Win32_PhysicalMemory)
$ramGB = [math]::Round(($mem | Measure-Object Capacity -Sum).Sum / 1GB)
$ramMT = ($mem | Select-Object -First 1).ConfiguredClockSpeed
$ddr   = $(switch (($mem | Select-Object -First 1).SMBIOSMemoryType) { 34 { 'DDR5' } 26 { 'DDR4' } default { '' } })
# algumas placas informam o clock real (metade). DDR5 nunca roda abaixo de 4000, DDR4 na pratica nunca abaixo de 2133
if ($ramMT -and (($ddr -eq 'DDR5' -and $ramMT -lt 3700) -or ($ddr -eq 'DDR4' -and $ramMT -lt 1700))) { $ramMT = $ramMT * 2 }

#endregion


