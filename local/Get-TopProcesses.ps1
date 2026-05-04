param(
    [int]$Top = 10
)

function Get-TopProcesses {
    param(
        [int]$Top
    )

    Get-Process |
    Sort-Object WorkingSet -Descending |
    Select-Object -First $Top `
        Name,
        Id,
        @{Name="MemoryMB"; Expression={[math]::Round($_.WorkingSet / 1MB, 2)}},
        @{Name="CPUTime"; Expression={$_.CPU}}
}

Get-TopProcesses -Top $Top