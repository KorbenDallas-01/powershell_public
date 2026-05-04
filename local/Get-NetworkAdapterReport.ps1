param(
    [string]$ComputerName = "localhost"
)

function Get-NetworkAdapterReport {
    param(
        [string]$ComputerName
    )

    Get-WmiObject Win32_NetworkAdapterConfiguration -ComputerName $ComputerName |
    Where-Object { $_.IPEnabled -eq $true } |
    Select-Object Description,
        @{Name="IPAddress"; Expression={$_.IPAddress[0]}},
        @{Name="Subnet"; Expression={$_.IPSubnet[0]}},
        @{Name="Gateway"; Expression={$_.DefaultIPGateway[0]}},
        @{Name="DNSServers"; Expression={$_.DNSServerSearchOrder -join ", "}}
}

Get-NetworkAdapterReport -ComputerName $ComputerName