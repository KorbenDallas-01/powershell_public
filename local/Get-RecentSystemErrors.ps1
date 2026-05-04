param(
    [int]$Days = 1,
    [int]$MaxEvents = 20
)

function Get-RecentSystemErrors {
    param(
        [int]$Days,
        [int]$MaxEvents
    )

    $filter = @{
        LogName   = "System"
        Level     = 2
        StartTime = (Get-Date).AddDays(-$Days)
    }

    Get-WinEvent -FilterHashtable $filter |
    Select-Object -First $MaxEvents TimeCreated, Id, ProviderName, Message
}

Get-RecentSystemErrors -Days $Days -MaxEvents $MaxEvents