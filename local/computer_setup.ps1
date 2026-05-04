﻿### 1. Dodawanie uzytkownika IBE
$current = (Get-ChildItem Env:USERNAME).Value
if($current -ne 'ibe' -or $current -ne 'IBE'){
    Rename-LocalUser -Name $current -NewName IBE
}

fsutil behavior set DisableLastAccess 1
fsutil behavior set EncryptPagingFile 0

$password = ConvertTo-SecureString -AsPlainText "P@ssw0rd" -Force
#Write-Host "[#] Creating Administrator: IBE " -ForegroundColor Gray -NoNewline
#net user IBE /add | Out-Null
#net localgroup Administratorzy IBE /add | Out-Null

Set-LocalUser -Name IBE -PasswordNeverExpires:$true -Password $password 
#Write-Host " => [OK]" -ForegroundColor Green
### 6. Wylaczanie hibernacji
Write-Host "`n`t[#] Wyłącz hibernacje " -ForegroundColor DarkYellow -NoNewline
powercfg.exe /hibernate off
Write-Host " => [OK]" -ForegroundColor Green

Write-Host "`n`t[#] Zamknięta pokrywa: nic nie rób " -ForegroundColor DarkYellow -NoNewline
### 7. zamkniecie klapy - nic nie rob
powercfg -SETACVALUEINDEX SCHEME_CURRENT 4f971e89-eebd-4455-a8de-9e59040e7347 5ca83367-6e45-459f-a27b-476b1d01c936 0
powercfg -SETDCVALUEINDEX SCHEME_CURRENT 4f971e89-eebd-4455-a8de-9e59040e7347 5ca83367-6e45-459f-a27b-476b1d01c936 0
Write-Host " => [OK]" -ForegroundColor Green

Write-Host "`n`t[#] Przycisk uśpij: nic nie rób " -ForegroundColor DarkYellow -NoNewline
### 8. przycisk uspienia - nic nie rob
powercfg -SETACVALUEINDEX SCHEME_CURRENT 4f971e89-eebd-4455-a8de-9e59040e7347 96996bc0-ad50-47ec-923b-6f41874dd9eb 0
powercfg -SETDCVALUEINDEX SCHEME_CURRENT 4f971e89-eebd-4455-a8de-9e59040e7347 96996bc0-ad50-47ec-923b-6f41874dd9eb 0
Write-Host " => [OK]" -ForegroundColor Green

Write-Host "`n`t[#] Przycisk wyłącz: wyłącz windows " -ForegroundColor DarkYellow -NoNewline
### 9. przycisk zamknij - zamknij
powercfg -SETACVALUEINDEX SCHEME_CURRENT 4f971e89-eebd-4455-a8de-9e59040e7347 7648efa3-dd9c-4e3e-b566-50f929386280 3
powercfg -SETDCVALUEINDEX SCHEME_CURRENT 4f971e89-eebd-4455-a8de-9e59040e7347 7648efa3-dd9c-4e3e-b566-50f929386280 3
Write-Host " => [OK]" -ForegroundColor Green

Write-Host "`n`t[#] Nigdy nie wyłączaj wyświetlacza (AC)" -ForegroundColor DarkYellow -NoNewline
powercfg -change -monitor-timeout-ac 0
Write-Host " => [OK]" -ForegroundColor Green
#powercfg -change -monitor-timeout-dc 3

Write-Host "`n`t[#] Nigdy nie usypiaj (AC)" -ForegroundColor DarkYellow -NoNewline
powercfg.exe -x -standby-timeout-ac 0
Write-Host " => [OK]" -ForegroundColor Green
Clear-Host
$mn = hostname

do{Clear-Host
    do{ 
       Write-Host "`n"
       Write-Host "`n`tObecna nazwa maszyny: " -ForegroundColor Green -NoNewline
       Write-Host "$mn" -ForegroundColor Red
       Write-Host "`n`tPodaj nazwe maszyny: " -ForegroundColor Green -NoNewline
       $hostname = (Read-Host).Trim()
       Clear-Host
        if($hostname.Length -gt 0){break}
        else{
         Write-Host "`n"
         Write-Host "`n`t! Nazwa nie może być pusta !" -ForegroundColor Red      
        }
       }while($true)

    do{ Write-Host "`n"
        Write-Host "`n`tPodaj nazwe użytkownika: " -ForegroundColor Green -NoNewline
        $name = (Read-Host).Trim()
        Clear-Host
        if($name.Length -gt 0){break}
        else{
      Write-Host "`n"
      Write-Host "`n`t! Nazwa nie moźe być pusta !" -ForegroundColor Red
        }
       }while($true)

    #if($x1.Length -ne 0 -and $x2.Length -ne 0)
    $quit = $true
    #else
    #{$quit = $false}

}Until($quit)
Clear-Host


$drive = Get-WMIObject Win32_LogicalDisk | Where-Object { $_.DriveType -eq 2 } | Select-Object DeviceID -ExpandProperty DeviceID

foreach($dr in $drive){
    if(Test-Path "$dr\serials\ecco.txt"){
    $d = $dr
    }
}

$s = Get-WmiObject win32_bios|select serialnumber -ExpandProperty serialnumber
Write-Host "`n`t[#] Zapisywanie SN na USB " -ForegroundColor DarkYellow -NoNewline
@(" `n$hostname`n$s") + (Get-Content $d\serials\ecco.txt) | Set-Content $d\serials\ecco.txt -Encoding UTF8
Write-Host " => [OK]" -ForegroundColor Green

#Write-Host "[#] Creating Administrator: IBE " -ForegroundColor Gray -NoNewline
net user $name /add | Out-Null
net localgroup Administratorzy $name /add | Out-Null

Set-LocalUser -Name $name -PasswordNeverExpires:$true
#Write-Host " => [OK]" -ForegroundColor Green

Get-LocalUser |where -FilterScript {$_.name -ne "IBE" -and $_.name -ne $name -and $_.enabled -eq $true}|Disable-LocalUser

if($hostname -ne $mn){
Rename-Computer $hostname -Force -Restart
Write-Host "restarting"
}
Write-Host "`n`t! Nazwa maszyny nie została zmieniona." -ForegroundColor Red
Write-Host "`n`t! Możesz wyłączyć terminal" -ForegroundColor Red
$wshell = New-Object -ComObject Wscript.Shell
$wshell.Popup("Wszystkie ustawienia zapisane.`nNazwa komputera nie została zmieniona.`nReset nie jest wymagany.",0,"Bląd")
exit