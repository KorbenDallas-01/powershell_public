param(
    [Parameter(Mandatory)]
    [string]$CsvPath,

    [Parameter(Mandatory)]
    [string]$DefaultPassword
)

function New-BulkADUsers {
    param(
        [string]$CsvPath,
        [string]$DefaultPassword
    )

    $securePassword = ConvertTo-SecureString $DefaultPassword -AsPlainText -Force
    $users = Import-Csv -Path $CsvPath

    foreach ($user in $users) {
        $params = @{
            Name                  = "$($user.FirstName) $($user.LastName)"
            GivenName             = $user.FirstName
            Surname               = $user.LastName
            SamAccountName        = $user.SamAccountName
            UserPrincipalName     = "$($user.SamAccountName)@firma.local"
            Department            = $user.Department
            Path                  = $user.OU
            AccountPassword       = $securePassword
            Enabled               = $true
            ChangePasswordAtLogon = $true
        }

        try {
            New-ADUser @params

            [PSCustomObject]@{
                User   = $user.SamAccountName
                Status = "Created"
            }
        }
        catch {
            [PSCustomObject]@{
                User   = $user.SamAccountName
                Status = "Failed"
                Error  = $_.Exception.Message
            }
        }
    }
}

New-BulkADUsers -CsvPath $CsvPath -DefaultPassword $DefaultPassword