param(
    [Parameter(Mandatory)]
    [string[]]$UserName
)

function Test-LocalUsers {
    param(
        [string[]]$UserName
    )

    foreach ($name in $UserName) {
        $user = Get-LocalUser -Name $name -ErrorAction SilentlyContinue

        [PSCustomObject]@{
            UserName = $name
            Exists   = [bool]$user
            Enabled  = if ($user) { $user.Enabled } else { $null }
        }
    }
}

Test-LocalUsers -UserName $UserName