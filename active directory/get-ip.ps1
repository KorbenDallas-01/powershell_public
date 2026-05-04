Get-Job|Remove-Job
$jobs = Get-ADComputer -Filter * -Properties name,ipv4address|select name -ExpandProperty name |
       Where-Object {$_ -ne 'DC1'}|ForEach-Object -Process {Test-Connection $_ -AsJob -Count 2 -Verbose}

Wait-Job -Job $jobs|Out-Null


$activeComputers = @()
foreach ($job in $jobs) {
    $result = Receive-Job -Job $job
    if ($result.StatusCode -eq 0) {
        $activeComputers += $result[1].Address
    } 
}
foreach($a in $activeComputers){
Write-Host $a -ForegroundColor Green
}
Get-Job|Remove-Job
$jobs = Get-ADComputer -Filter * |
        Where-Object {$_.Name -ne 'DC1'}|
        ForEach-Object -Process {Test-Connection $_.Name -AsJob -Count 2 -Verbose}

Wait-Job -Job $jobs|Out-Null


$activeComputers = @()
foreach ($job in $jobs) {
    $result = Receive-Job -Job $job
    if ($result.StatusCode -eq 0) {
        $activeComputers += $result[1].ipv4Address
    } 
}
foreach($a in $activeComputers){
Write-Host $a -ForegroundColor Green
}
 #$result[1].ipv4Address

