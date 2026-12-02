# -Todo recupera los ajustes y estados de paquetes del respaldo de esta TV.
param([switch]$Todo, [Parameter(Mandatory = $true)][string]$Ip, [string]$RespaldoAnterior)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'firetv-adb.ps1')

if ($RespaldoAnterior -and -not $Todo) { throw '-RespaldoAnterior requiere -Todo.' }
Connect-Tv $Ip
$lock = Open-TvBackupLock
try {
    if ($Todo) {
        if ($RespaldoAnterior) {
            $backup = Read-LegacyTvBackup $RespaldoAnterior
            Write-Warning 'El respaldo anterior no contiene la identidad de la TV. Se usaran los ajustes del directorio indicado y el estado efectivo de los paquetes.'
        } elseif (Test-Path -LiteralPath $script:BackupPath -PathType Leaf) {
            $backup = Read-TvBackup
        } else {
            throw 'No existe un respaldo compatible para esta TV. Puedes quitar Inicio ATV sin usar -Todo.'
        }
        $installed = Get-TvPackages
        if ($RespaldoAnterior) { $disabled = Get-TvPackages -Disabled }
        foreach ($entry in $backup.packages.PSObject.Properties) {
            if ($entry.Name -cnotin $installed) { continue }
            $current = if ($RespaldoAnterior) {
                if ($entry.Name -cin $disabled) { 3 } else { 1 }
            } else { Get-TvPackageState $entry.Name }
            if ($current -ne $entry.Value) {
                Set-TvPackageState $entry.Name $entry.Value
            }
        }
        foreach ($key in $script:OptimizedSettings.Keys) {
            $value = $backup.settings.PSObject.Properties[$key].Value
            if ((Get-TvSetting $key) -cne $value) { Set-TvSetting $key $value }
        }
    }

    Remove-TvLauncher

    if ($Todo -and -not $RespaldoAnterior) {
        $stamp = [DateTime]::UtcNow.ToString('yyyyMMdd-HHmmss-fffffff')
        [IO.File]::Move($script:BackupPath, "$script:BackupPath.restaurado-$stamp")
        'Optimizacion restaurada y respaldo archivado.'
    }
    'Inicio ATV retirado. Se conservaron los otros servicios de accesibilidad.'
} finally {
    $lock.Dispose()
}
