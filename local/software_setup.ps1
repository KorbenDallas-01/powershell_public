$ErrorActionPreference = 'SilentlyContinue'
$Script:ProgressPreference = "SilentlyContinue"

function Log-Error {
    param (
        [string]$Message
    )
    $USB = Get-USBDrive
    $logFile = "$USB\error.log"
    "$((Get-Date).ToString('yyyy-MM-dd HH:mm:ss')) - $Message" | Out-File -Append -FilePath $logFile
}

function Get-USBDrive {
    try {
        $usbDrives = Get-WMIObject Win32_LogicalDisk | Where-Object { $_.DriveType -eq 2 } | Select-Object DeviceID -ExpandProperty DeviceID
        foreach($usb in $usbDrives){
            if(Test-Path "$usb\epi_win_live_installer.exe"){return $usb}}     
  } catch {
        Log-Error "Error in Get-USBDrive: $_"
        return $null
    }
}

$spath      = Get-USBDrive
$sharepath  = "$spath\Scripts\logs"
$username   = $env:USERNAME
$hostname   = hostname
$version    = $PSVersionTable.PSVersion.ToString()
$datetime   = Get-Date -f 'yyyyMMddHHmmss'
$filename   = "Transcript-${username}-${hostname}-${version}-${datetime}.txt"
$Transcript = (Join-Path -Path $sharepath -ChildPath $filename).ToString()
Start-Transcript

function Enable-SystemRestore {
    param (
        [string]$Drive = "C:\"
    )
    try {
        Enable-ComputerRestore -Drive $Drive -Verbose
        Checkpoint-Computer -Description (Get-Date -Format "dd/MM/yyyy") -Verbose
    } catch {
        Log-Error "Error in Enable-SystemRestore: $_"
    }
}

function Find-InstallerFile {
    param (
        [string]$FileName = "epi_win_live_installer.exe"
    )
    try {
        $drives = Get-USBDrive
        foreach ($drive in $drives) {
            if (Test-Path "$drive\$FileName") {
                return $drive
            }
        }
        return $null
    } catch {
        Log-Error "Error in Find-InstallerFile: $_"
        return $null
    }
}

function Install-FortiClient {
    param (
        [string]$InstallerPath
    )
    try {
        Write-Host "`n`t[#] Installing FortiClient VPN silently..." -ForegroundColor Red -NoNewline
        Start-Process -FilePath $InstallerPath -ArgumentList "/quiet /norestart" -Wait
        Write-Host "<= [OK]" -ForegroundColor Green
    } catch {
        Log-Error "Error in Install-FortiClient: $_"
    }
}

function Configure-FortiClientVPN {
    try {
        $computername = hostname 
        $vpnRegistryPath = "HKLM:\SOFTWARE\Fortinet\FortiClient\Sslvpn\Tunnels\$computername"
        if (!(Test-Path -LiteralPath $vpnRegistryPath)) {
            New-Item -Path $vpnRegistryPath -Force
        }
        New-ItemProperty -Path $vpnRegistryPath -Name 'Description' -Value $env:USERNAME -PropertyType String -Force
        New-ItemProperty -Path $vpnRegistryPath -Name 'Server' -Value '176.107.119.126:10443' -PropertyType String -Force
        New-ItemProperty -Path $vpnRegistryPath -Name 'promptusername' -Value 0 -PropertyType DWord -Force
        New-ItemProperty -Path $vpnRegistryPath -Name 'promptcertificate' -Value 0 -PropertyType DWord -Force
        New-ItemProperty -Path $vpnRegistryPath -Name 'ServerCert' -Value '0' -PropertyType String -Force
    } catch {
        Log-Error "Error in Configure-FortiClientVPN: $_"
    }
}

function Get-LatestPrinterDriver {
    try {
        $RepoPath = 'C:\Windows\System32\DriverStore\FileRepository'
        $infPath = Get-ChildItem -Path $RepoPath -Filter "KO*.inf" -Recurse -File |
            Sort-Object -Property LastWriteTime -Descending |
            Select-Object -First 1 -ExpandProperty FullName
        return $infPath
    } catch {
        Log-Error "Error in Get-LatestPrinterDriver: $_"
        return $null
    }
}

function Get-PrinterNameFromInf {
    param (
        [string]$InfPath
    )
    try {
        $infContent = Get-Content -Path $InfPath
        $results = @()
        foreach ($line in $infContent) {
            if ($line -match '^(.*?)\s*=\s*DriverInstall') {
                $results += $matches[1].Trim()
            }
        }
        return ($results | Select-Object -First 1).Replace("`"",'').Trim()
    } catch {
        Log-Error "Error in Get-PrinterNameFromInf: $_"
        return $null
    }
}

function Install-PrinterDriver {
    param (
        [string]$DriverInfPath
    )
    try {
        pnputil.exe /add-driver "$DriverInfPath" /install 
        pnputil.exe -i -a "$DriverInfPath"
    } catch {
        Log-Error "Error in Install-PrinterDriver: $_"
    }
}

function Install-Printer {
    try{
        $infPath = Get-LatestPrinterDriver
        if ($infPath){
            $printerName = Get-PrinterNameFromInf -InfPath $infPath
            if ($printerName){
                Add-PrinterDriver -Name $printerName -InfPath $infPath
            }else {
                Log-Error "Printer name not found in INF file."
            }
        }else{
            $pset = Get-USBDrive
            Install-PrinterDriver -DriverInfPath "$pset\Konica\driver\x64\PCL6\KOBxxK__01.inf"
            $infPath = Get-LatestPrinterDriver
            $printerName = Get-PrinterNameFromInf -InfPath $infPath
            Add-PrinterDriver -Name $printerName -InfPath $infPath 
        }
        }catch {
            Log-Error "Error in Install-Printer: $_"
        }
}

function Uninstall-Internals {
        $TeamsPath = [System.IO.Path]::Combine($env:LOCALAPPDATA, 'Microsoft', 'Teams')
        $TeamsUpdateExePath = [System.IO.Path]::Combine($TeamsPath, 'Update.exe')

        Write-Host "`n`t[#] Stopping Teams process..." -ForegroundColor Red -NoNewline
        Stop-Process -Name "*teams*" -Force -ErrorAction SilentlyContinue
        Write-Host " <=[OK]" -ForegroundColor Green
        
        Write-Host "`n`t[#] Uninstalling Teams from AppData\Microsoft\Teams" -ForegroundColor Red -NoNewline
        if ([System.IO.File]::Exists($TeamsUpdateExePath)) {
            # Uninstall app
            $proc = Start-Process $TeamsUpdateExePath "-uninstall -s" -PassThru
            $proc.WaitForExit()
        }
         Write-Host " <=[OK]" -ForegroundColor Green

        Write-Host "`n`t[#] Removing Teams AppxPackage..." -ForegroundColor Red -NoNewline
        Get-AppxPackage "*Teams*" | Remove-AppxPackage -ErrorAction SilentlyContinue
        Get-AppxPackage "*Teams*" -AllUsers | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue
        Write-Host " <=[OK]" -ForegroundColor Green
        Write-Host "`n`t[#] Deleting Teams directory" -ForegroundColor Red -NoNewline
        if ([System.IO.Directory]::Exists($TeamsPath)) {
            Remove-Item $TeamsPath -Force -Recurse -ErrorAction SilentlyContinue
        }
        Write-Host " <=[OK]" -ForegroundColor Green
        Write-Host "`n`t[#] Deleting Teams uninstall registry key" -ForegroundColor Red -NoNewline
        # Uninstall from Uninstall registry key UninstallString
        $us = (Get-ChildItem -Path HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall, HKLM:\SOFTWARE\Wow6432Node\Microsoft\Windows\CurrentVersion\Uninstall | Get-ItemProperty | Where-Object { $_.DisplayName -like '*Teams*'}).UninstallString
        if ($us.Length -gt 0) {
            $us = ($us.Replace('/I', '/uninstall ') + ' /quiet').Replace('  ', ' ')
            $FilePath = ($us.Substring(0, $us.IndexOf('.exe') + 4).Trim())
            $ProcessArgs = ($us.Substring($us.IndexOf('.exe') + 5).Trim().replace('  ', ' '))
            $proc = Start-Process -FilePath $FilePath -Args $ProcessArgs -PassThru
            $proc.WaitForExit()
        }
        Write-Host " <=[OK]" -ForegroundColor Green
    Write-Host "`n`t[#] Removing windows apps" -ForegroundColor Red -NoNewline
    Get-AppxPackage *solitairecollection* | Remove-AppxPackage -ErrorAction SilentlyContinue
    Get-AppxPackage *xbox* | Remove-AppxPackage -ErrorAction SilentlyContinue
    Get-AppxPackage *spotify* | Remove-AppxPackage -ErrorAction SilentlyContinue

    Write-Host " => [OK]" -ForegroundColor Green
}

function Install-Chrome {

    function Get-DownloadsFolder {
        try {
            return Get-ItemPropertyValue -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders" -Name "{374DE290-123F-4565-9164-39C4925E467B}"
        } catch {
            Log-Error "Error in Get-DownloadsFolder: $_"
            return "$env:USERPROFILE\Downloads"
        }
    }

    function Create-XMLRequest {
        try {
            $XML = @"
<?xml version="1.0" encoding="UTF-8"?>
<request protocol="3.0" ismachine="1" installsource="ondemand" dedup="cr">
    <hw physmemory="4" sse3="1"/>
    <os platform="win" version="10.0" arch="x64"/>
    <app appid="{8A69D345-D564-463C-AFF1-A69D9E530F96}" release_channel="stable"><updatecheck/></app>
</request>
"@
            Set-Content -Path "$DownloadsFolder\in.xml" -Value $XML -Encoding UTF8 -Force
        } catch {
            Log-Error "Error in Create-XMLRequest: $_"
        }
    }

    function Download-ChromeInstaller {
        try {
            $InputFile = "$DownloadsFolder\in.xml"
            $OutputFile = "$DownloadsFolder\out.xml"
            $Parameters = @{ Uri = "https://tools.google.com/service/update2"; Method = "POST"; ContentType = "text/xml"; InFile = $InputFile; OutFile = $OutputFile; UseBasicParsing = $true }
            Invoke-WebRequest @Parameters
            [xml]$XMLFile = Get-Content -Path $OutputFile -Encoding UTF8 -Force
            $FirstPart = $XMLFile.response.app.updatecheck.urls.url.codebase | Where-Object {$_ -match "https"} | Select-Object -Index 1
            $SecondPart = ($XMLFile.response.app.updatecheck.manifest.packages.package).name
            return "$($FirstPart)$($SecondPart)"
        } catch {
            Log-Error "Error in Download-ChromeInstaller: $_"
            return $null
        }
    }

    function Install-ChromeFromURL {
        param ([string]$InstallerURL)
        try {
            $InstallerPath = "$DownloadsFolder\chrome_installer.exe"
            Invoke-WebRequest -Uri $InstallerURL -OutFile $InstallerPath -Verbose
            Start-Process -FilePath $InstallerPath -Wait
        } catch {
            Log-Error "Error in Install-ChromeFromURL: $_"
        }
    }

    function Cleanup-Files {
        try {
            Remove-Item -Path "$DownloadsFolder\in.xml", "$DownloadsFolder\out.xml" -Force -ErrorAction SilentlyContinue
        } catch {
            Log-Error "Error in Cleanup-Files: $_"
        }
    }

    Write-Host "`n`t[#] Installing Google Chrome... " -ForegroundColor Green -NoNewline
    $DownloadsFolder = Get-DownloadsFolder
    Create-XMLRequest
    $InstallerURL = Download-ChromeInstaller
    if ($InstallerURL) {
        Install-ChromeFromURL -InstallerURL $InstallerURL
        Cleanup-Files
        Write-Host " => [OK]" -ForegroundColor Green
    } else {
        Log-Error "Chrome installer URL not found."
        Write-Host " => [FAILED]" -ForegroundColor Red
    }
    Write-Host "<= [OK]" -ForegroundColor Green
}

function Install-AdobeReader {
    
    Write-Host "`n`t[#] Installing Adobe Reader... " -ForegroundColor Green -NoNewline
    try {
        $TwoLetterISOLanguageName = 'pl'
        $Parameters = @{ Uri = "https://rdc.adobe.io/reader/products?lang=$($TwoLetterISOLanguageName)&site=enterprise&os=Windows%2011&api_key=dc-get-adobereader-cdn"; UseBasicParsing = $true }
        $displayName = (Invoke-RestMethod @Parameters).products.reader.displayName
        $Version = (Invoke-RestMethod @Parameters).products.reader.version.Replace(".", "")
        $Parameters = @{ Uri = "https://rdc.adobe.io/reader/downloadUrl?name=$($displayName)&os=Windows%2011&site=enterprise&lang=$($TwoLetterISOLanguageName)&api_key=dc-get-adobereader-cdn"; UseBasicParsing = $true }
        $DownloadURL = (Invoke-RestMethod @Parameters).downloadURL
        $SaveName = (Invoke-RestMethod @Parameters).saveName
        $InstallerPath = "$env:USERPROFILE\Downloads\$SaveName"
        Invoke-WebRequest -Uri $DownloadURL -OutFile $InstallerPath -Verbose
        Start-Process -FilePath $InstallerPath -ArgumentList "/msi EULA_ACCEPT=YES /qn" -Wait -Verbose
        Write-Host " => [OK]" -ForegroundColor Green
    } catch {
        Log-Error "Error in Install-AdobeReader: $_"
        Write-Host " => [FAILED]" -ForegroundColor Red
    }
    Write-Host "<= [OK]" -ForegroundColor Green
}


# Execute the function

# Main Execution
Enable-SystemRestore
$exepath = Find-InstallerFile
if ($exepath) {
    $installerPath = "$exepath\VPN\FortiClientVPNSetup_6.4.3.1608_x64.exe"
    Install-FortiClient -InstallerPath $installerPath
    Configure-FortiClientVPN
    Install-Printer

    Uninstall-Internals
    Install-Chrome
    Install-AdobeReader

} else {
    Log-Error "Installer file not found on any connected USB drive."
    Write-Host "Installer file not found on any connected USB drive."
}