param(
    [string]$ComputerName = "localhost"
)

function Get-UptimeReport {
    param(
        [string]$ComputerName
    )

    $os = Get-WmiObject Win32_OperatingSystem -ComputerName $ComputerName
    $lastBoot = $os.ConvertToDateTime($os.LastBootUpTime)

    [PSCustomObject]@{
        ComputerName = $os.CSName
        LastBoot     = $lastBoot
        UptimeDays   = ((Get-Date) - $lastBoot).Days
        OS           = $os.Caption
    }
}

Get-UptimeReport -ComputerName $ComputerName