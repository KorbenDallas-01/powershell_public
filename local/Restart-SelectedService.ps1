param(
    [Parameter(Mandatory)]
    [string]$ServiceName,

    [switch]$Force
)

function Restart-SelectedService {
    param(
        [string]$ServiceName,
        [switch]$Force
    )

    $params = @{
        Name        = $ServiceName
        ErrorAction = "Stop"
    }

    if ($Force) {
        $params.Force = $true
    }

    try {
        Restart-Service @params

        [PSCustomObject]@{
            Service = $ServiceName
            Result  = "Restarted successfully"
        }
    }
    catch {
        [PSCustomObject]@{
            Service = $ServiceName
            Result  = "Failed"
            Error   = $_.Exception.Message
        }
    }
}

Restart-SelectedService -ServiceName $ServiceName -Force:$Force