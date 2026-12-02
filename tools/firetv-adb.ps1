$script:LauncherPackage = 'com.josue.atvhome'
$script:LauncherServices = @("$script:LauncherPackage/com.josue.atvhome.HomeService", "$script:LauncherPackage/.HomeService")
$script:OptimizedSettings = [ordered]@{
    'global/window_animation_scale' = '0.5'
    'global/transition_animation_scale' = '0.5'
    'global/animator_duration_scale' = '0.5'
    'global/com.amazon.tv.settings.featured_item_video_enabled' = '0'
    'global/com.amazon.tv.settings.featured_item_video_volume' = '0.0'
    'secure/advertisingIdApp:interestBasedAds:value' = '0'
    'secure/settingsApp:appUsageData:value' = '0'
    'secure/settingsApp:deviceUsageData:value' = '0'
    'secure/usage_metrics_marketing_enabled' = '0'
}
$script:OptimizedPackages = @(
    'com.amazon.tv.acr', 'com.amazon.device.telemetry.emitter', 'com.amazon.dp.logger',
    'com.amazon.perfcollection', 'com.amazon.wirelessmetrics.service', 'com.amazon.neo.minerva.logcat',
    'com.amazon.minitv.android.app', 'com.amazon.shoptv.client', 'com.amazon.shoptv.firetv.client',
    'com.amazon.gamehub', 'com.amazon.bueller.photos', 'com.amazon.bueller.music', 'com.amazon.sneakpeek',
    'com.amazon.ods.kindleconnect', 'com.amazon.tv.earlyaccess', 'com.amazon.smarthomemapviewapp',
    'com.amazon.storm.lightning.tutorial', 'com.amazon.tmm.tutorial'
)
$script:PackageCommands = @('default-state', 'enable', 'disable', 'disable-user', 'disable-until-used')

function Invoke-TvAdb {
    param([string]$Operation, [string[]]$Arguments)
    # Windows PowerShell puede tratar stderr como error incluso cuando ADB inicia bien.
    $ErrorActionPreference = 'Continue'
    $PSNativeCommandUseErrorActionPreference = $false
    $output = & $script:Adb @Arguments 2>&1
    if ($LASTEXITCODE -ne 0) {
        throw "ADB fallo al $Operation (codigo $LASTEXITCODE). Comprueba la conexion y la autorizacion en la TV."
    }
    return (($output | ForEach-Object { [string]$_ }) -join "`n").TrimEnd("`r", "`n")
}

function Invoke-TvShell {
    param([string]$Operation, [string[]]$Arguments)
    # ADB entrega una linea a la shell de Android. Cada argumento se cita por separado.
    $command = ($Arguments | ForEach-Object { "'" + $_.Replace("'", "'\''") + "'" }) -join ' '
    return Invoke-TvAdb $Operation @('-s', $script:Target, 'shell', $command)
}

function Connect-Tv {
    param([string]$Ip)
    $address = $null
    if ($Ip -notmatch '^\d{1,3}(\.\d{1,3}){3}$' -or -not [Net.IPAddress]::TryParse($Ip, [ref]$address)) {
        throw 'Indica la direccion IPv4 de la Fire TV con -Ip.'
    }
    $script:Target = "${Ip}:5555"
    $script:Adb = (Get-Command adb -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1).Source
    if (-not $script:Adb -and $env:LOCALAPPDATA) {
        $wingetAdb = Join-Path $env:LOCALAPPDATA 'Microsoft\WinGet\Packages\Google.PlatformTools_Microsoft.Winget.Source_8wekyb3d8bbwe\platform-tools\adb.exe'
        if (Test-Path -LiteralPath $wingetAdb -PathType Leaf) { $script:Adb = $wingetAdb }
    }
    if (-not $script:Adb) { throw 'No se encontro adb. Instala Android Platform Tools y agrega adb a PATH.' }
    Invoke-TvAdb 'conectar con la TV' @('connect', $script:Target) | Out-Null
    if ((Invoke-TvAdb 'verificar la conexion' @('-s', $script:Target, 'get-state')) -cne 'device') {
        throw 'La Fire TV no esta conectada o autorizada.'
    }

    $serial = Invoke-TvShell 'leer la identidad de la TV' @('getprop', 'ro.serialno')
    if ($serial -notmatch '^[A-Za-z0-9_-]{4,80}$' -or $serial -in @('unknown', '0123456789ABCDEF')) {
        throw 'No se pudo identificar la Fire TV de forma fiable.'
    }
    $hash = [Security.Cryptography.SHA256]::Create()
    try { $script:DeviceId = [BitConverter]::ToString($hash.ComputeHash([Text.Encoding]::UTF8.GetBytes($serial))).Replace('-', '') }
    finally { $hash.Dispose() }
}

function Open-TvBackupLock {
    $folder = Join-Path (Split-Path -Parent $PSScriptRoot) 'backup'
    New-Item -ItemType Directory -Path $folder -Force | Out-Null
    $script:BackupPath = Join-Path $folder "optimizacion-$script:DeviceId.json"
    try { return [IO.File]::Open("$script:BackupPath.lock", 'OpenOrCreate', 'ReadWrite', 'None') }
    catch { throw 'No se pudo bloquear el respaldo. Comprueba que no haya otra operacion o un problema de acceso.' }
}

function Get-TvSetting {
    param([string]$Key)
    $namespace, $name = $Key.Split('/', 2)
    $value = Invoke-TvShell "leer $Key" @('settings', '--user', '0', 'get', $namespace, $name)
    if ($value -ceq 'null') { return $null }
    return $value
}

function Set-TvSetting {
    param([string]$Key, $Value)
    $namespace, $name = $Key.Split('/', 2)
    if ($null -eq $Value) {
        Invoke-TvShell "borrar $Key" @('settings', '--user', '0', 'delete', $namespace, $name) | Out-Null
    } else {
        Invoke-TvShell "escribir $Key" @('settings', '--user', '0', 'put', $namespace, $name, [string]$Value) | Out-Null
    }
    if ((Get-TvSetting $Key) -cne $Value) { throw "No se aplico el ajuste $Key." }
}

function Get-TvPackages {
    param([switch]$Disabled)
    $arguments = @('pm', 'list', 'packages', '--user', '0')
    if ($Disabled) { $arguments += '-d' }
    $output = Invoke-TvShell 'listar los paquetes' $arguments
    $lines = @($output -split '\r?\n' | Where-Object { $_ })
    if ((!$Disabled -and !$lines.Count) -or ($lines | Where-Object { $_ -notmatch '^package:[A-Za-z0-9_.]+$' })) {
        throw 'ADB devolvio una lista de paquetes invalida.'
    }
    return @($lines | ForEach-Object { $_.Substring(8) })
}

function Get-TvPackageState {
    param([string]$Package)
    $output = Invoke-TvShell "leer el estado de $Package" @('dumpsys', 'package', $Package)
    $state = [regex]::Match($output, '(?m)^\s*User 0:[^\r\n]*\benabled=([0-4])(?:\s|$)')
    if (-not $state.Success) { throw "No se pudo identificar el estado de $Package." }
    return [int]$state.Groups[1].Value
}

function Set-TvPackageState {
    param([string]$Package, [int]$State)
    Invoke-TvShell "cambiar el estado de $Package" @('pm', $script:PackageCommands[$State], '--user', '0', $Package) | Out-Null
    if ((Get-TvPackageState $Package) -ne $State) { throw "No se aplico el estado de $Package." }
}

function Read-TvBackup {
    $backup = Get-Content -LiteralPath $script:BackupPath -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($backup.version -ne 1 -or $backup.device -cne $script:DeviceId -or $null -eq $backup.settings -or $null -eq $backup.packages) {
        throw 'El respaldo no es valido para esta Fire TV.'
    }
    foreach ($key in $script:OptimizedSettings.Keys) {
        $entry = $backup.settings.PSObject.Properties[$key]
        if ($null -eq $entry -or ($null -ne $entry.Value -and ($entry.Value -isnot [string] -or $entry.Value -notmatch '^[A-Za-z0-9.+_-]*$'))) {
            throw "El respaldo contiene un ajuste invalido para $key."
        }
    }
    foreach ($entry in $backup.packages.PSObject.Properties) {
        if ($entry.Name -cnotin $script:OptimizedPackages -or ($entry.Value -isnot [int] -and $entry.Value -isnot [long]) -or $entry.Value -notin @(0, 1, 2, 3, 4)) {
            throw 'El respaldo contiene un estado de paquete invalido.'
        }
    }
    return $backup
}

function Save-TvBackup {
    $settings = [ordered]@{}
    foreach ($key in $script:OptimizedSettings.Keys) {
        $value = Get-TvSetting $key
        if ($null -ne $value -and $value -notmatch '^[A-Za-z0-9.+_-]*$') {
            throw "El valor original de $key no tiene un formato reconocido. Se cancelo la optimizacion."
        }
        $settings[$key] = $value
    }
    $packages = [ordered]@{}
    $installed = Get-TvPackages
    foreach ($package in $script:OptimizedPackages) {
        if ($package -cin $installed) { $packages[$package] = Get-TvPackageState $package }
    }
    $backup = [ordered]@{ version = 1; device = $script:DeviceId; settings = $settings; packages = $packages }
    $temporary = "$script:BackupPath.$PID.tmp"
    try {
        $backup | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath $temporary -Encoding UTF8
        [IO.File]::Move($temporary, $script:BackupPath)
    } finally {
        if (Test-Path -LiteralPath $temporary) { Remove-Item -LiteralPath $temporary -Force }
    }
}

function Read-LegacyTvBackup {
    param([string]$Folder)
    $settings = [ordered]@{}
    foreach ($namespace in @('global', 'secure')) {
        $original = @{}
        $lines = Get-Content -LiteralPath (Join-Path $Folder "settings-$namespace.txt")
        if (-not ($lines -match '^[^=]+=') -or ($lines -match '^(error|exception|adb:)')) {
            throw "No se pudo validar el respaldo anterior de ajustes $namespace."
        }
        foreach ($line in $lines) {
            if ($line -match '^([^=]+)=(.*)$') { $original[$Matches[1]] = $Matches[2] }
        }
        foreach ($key in $script:OptimizedSettings.Keys | Where-Object { $_.StartsWith("$namespace/") }) {
            $value = $original[$key.Split('/', 2)[1]]
            if ($null -ne $value -and $value -notmatch '^[A-Za-z0-9.+_-]*$') {
                throw "El respaldo anterior contiene un ajuste invalido para $key."
            }
            $settings[$key] = $value
        }
    }
    $packageLines = Get-Content -LiteralPath (Join-Path $Folder 'packages-all.txt')
    $disabledLines = Get-Content -LiteralPath (Join-Path $Folder 'packages-disabled.txt')
    if (-not ($packageLines -match '^package:') -or ($packageLines | Where-Object { $_ -and $_ -notmatch '^package:' }) -or
        ($disabledLines | Where-Object { $_ -and $_ -notmatch '^package:' })) {
        throw 'No se pudo validar el respaldo anterior de paquetes.'
    }
    $included = @($packageLines | Where-Object { $_ -match '^package:' } | ForEach-Object {
        ($_ -split '=')[-1] -replace '^package:', ''
    })
    $packages = [ordered]@{}
    foreach ($package in $script:OptimizedPackages) {
        if ($package -cin $included) {
            $packages[$package] = if ("package:$package" -cin $disabledLines) { 3 } else { 1 }
        }
    }
    return [pscustomobject]@{ settings = [pscustomobject]$settings; packages = [pscustomobject]$packages }
}

function Remove-TvLauncher {
    if ($script:LauncherPackage -cin (Get-TvPackages)) {
        $result = Invoke-TvShell 'desinstalar Inicio ATV' @('pm', 'uninstall', '--user', '0', $script:LauncherPackage)
        if ($result -cne 'Success' -or $script:LauncherPackage -cin (Get-TvPackages)) {
            throw 'No se pudo desinstalar Inicio ATV.'
        }
    }
    $key = 'secure/enabled_accessibility_services'
    $current = Get-TvSetting $key
    if ($null -ne $current) {
        $services = @($current -split ':')
        $remaining = @($services | Where-Object { $_ -cnotin $script:LauncherServices })
        if ($remaining.Count -ne $services.Count) {
            $value = if ($remaining.Count) { $remaining -join ':' } else { $null }
            Set-TvSetting $key $value
        }
    }
    Invoke-TvShell 'abrir la pantalla de inicio' @('input', 'keyevent', 'KEYCODE_HOME') | Out-Null
}
