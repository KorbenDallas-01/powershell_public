param(
    [string]$ComputerName = "localhost"
)

function Get-HardwareReport {
    param(
        [string]$ComputerName
    )

    $computer = Get-WmiObject Win32_ComputerSystem -ComputerName $ComputerName

    [PSCustomObject]@{
        ComputerName = $computer.Name
        Manufacturer = $computer.Manufacturer
        Model        = $computer.Model
        RAM_GB       = [math]::Round($computer.TotalPhysicalMemory / 1GB, 2)
    }
}

Get-HardwareReport -ComputerName $ComputerName