param(
    [string]$ComputerName = "localhost",
    [int]$MinimumFreePercent = 20
)

function Get-HealthCheck {
    param(
        [string]$ComputerName,
        [int]$MinimumFreePercent
    )

    $os = Get-WmiObject Win32_OperatingSystem -ComputerName $ComputerName
    $system = Get-WmiObject Win32_ComputerSystem -ComputerName $ComputerName
    $disk = Get-WmiObject Win32_LogicalDisk -ComputerName $ComputerName -Filter "DeviceID='C:'"

    $freePercent = [math]::Round(($disk.FreeSpace / $disk.Size) * 100, 2)

    [PSCustomObject]@{
        ComputerName = $ComputerName
        OS           = $os.Caption
        RAM_GB       = [math]::Round($system.TotalPhysicalMemory / 1GB, 2)
        DiskC_FreeGB = [math]::Round($disk.FreeSpace / 1GB, 2)
        DiskC_FreePercent = $freePercent
        DiskStatus   = if ($freePercent -lt $MinimumFreePercent) { "Low space" } else { "OK" }
        CheckedAt    = Get-Date
    }
}

Get-HealthCheck -ComputerName $ComputerName -MinimumFreePercent $MinimumFreePercent