param(
    [string]$ComputerName = "localhost",
    [int]$MinimumFreePercent = 20
)

function Get-DiskUsageReport {
    param(
        [string]$ComputerName,
        [int]$MinimumFreePercent
    )

    Get-WmiObject Win32_LogicalDisk -ComputerName $ComputerName -Filter "DriveType=3" |
    Select-Object DeviceID,
        @{Name="SizeGB"; Expression={[math]::Round($_.Size / 1GB, 2)}},
        @{Name="FreeGB"; Expression={[math]::Round($_.FreeSpace / 1GB, 2)}},
        @{Name="FreePercent"; Expression={[math]::Round(($_.FreeSpace / $_.Size) * 100, 2)}},
        @{Name="Status"; Expression={
            if ((($_.FreeSpace / $_.Size) * 100) -lt $MinimumFreePercent) {
                "Low space"
            } else {
                "OK"
            }
        }}
}

Get-DiskUsageReport -ComputerName $ComputerName -MinimumFreePercent $MinimumFreePercent