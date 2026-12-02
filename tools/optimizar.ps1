# Guarda los valores originales de esta TV antes de aplicar ajustes reversibles.
param([Parameter(Mandatory = $true)][string]$Ip)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'firetv-adb.ps1')

Connect-Tv $Ip
$lock = Open-TvBackupLock
try {
    if (-not (Test-Path -LiteralPath $script:BackupPath -PathType Leaf)) { Save-TvBackup }
    $backup = Read-TvBackup
    "Respaldo de optimizacion: $script:BackupPath"

    foreach ($key in $script:OptimizedSettings.Keys) {
        $value = $script:OptimizedSettings[$key]
        if ((Get-TvSetting $key) -cne $value) { Set-TvSetting $key $value }
    }

    $installed = Get-TvPackages
    foreach ($entry in $backup.packages.PSObject.Properties) {
        if ($entry.Name -cin $installed -and $entry.Value -in @(0, 1) -and (Get-TvPackageState $entry.Name) -ne 3) {
            Set-TvPackageState $entry.Name 3
        }
    }
    'Optimizacion aplicada. El respaldo permite recuperar los valores originales.'
} finally {
    $lock.Dispose()
}
