$report = Get-CimInstance Win32_OperatingSystem |
Select-Object CSName,
    Caption,
    Version,
    @{Name="RAM_GB"; Expression={
        [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB,2)
    }}

$path = "C:\Temp\system_report.csv"

$exportParams = @{
    Path = $path
    NoTypeInformation = $true
}

$report | Export-Csv @exportParams

Write-Host "Report saved to $path"