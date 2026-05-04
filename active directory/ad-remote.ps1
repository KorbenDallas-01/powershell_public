param(
    [Parameter(Mandatory)]
    [string]$ComputerName,

    [PSCredential]$Credential,

    [string]$Command = "hostname",

    [switch]$UseSSL
)

function Invoke-RemoteCommand {
    param(
        [string]$ComputerName,
        [PSCredential]$Credential,
        [string]$Command,
        [switch]$UseSSL
    )

    # Build session parameters (splatting)
    $sessionParams = @{
        ComputerName = $ComputerName
        ErrorAction  = "Stop"
    }

    if ($Credential) {
        $sessionParams.Credential = $Credential
    }

    if ($UseSSL) {
        $sessionParams.UseSSL = $true
    }

    try {
        Write-Host "Connecting to $ComputerName..." -ForegroundColor Cyan

        $session = New-PSSession @sessionParams

        Write-Host "Connected. Running command..." -ForegroundColor Green

        $result = Invoke-Command -Session $session -ScriptBlock {
            param($cmd)

            Invoke-Expression $cmd
        } -ArgumentList $Command

        # Clean up session
        Remove-PSSession -Session $session

        [PSCustomObject]@{
            ComputerName = $ComputerName
            Command      = $Command
            Result       = $result
            Status       = "Success"
        }
    }
    catch {
        [PSCustomObject]@{
            ComputerName = $ComputerName
            Command      = $Command
            Status       = "Failed"
            Error        = $_.Exception.Message
        }
    }
}

# If no credential provided, prompt
if (-not $Credential) {
    $Credential = Get-Credential
}

Invoke-RemoteCommand `
    -ComputerName $ComputerName `
    -Credential $Credential `
    -Command $Command `
    -UseSSL:$UseSSL