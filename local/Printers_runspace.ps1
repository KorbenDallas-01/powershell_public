# Load assemblies required for WinForms and runspaces
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
#Add-Type -TypeDefinition "using System; using System.Management.Automation; using System.Management.Automation.Runspaces;"

# Create a new Runspace
$runspace = [runspacefactory]::CreateRunspace()
$runspace.Open()

# Create a new instance of a Form
$form = New-Object System.Windows.Forms.Form
$form.Text = "Printer Installation"
$form.Size = New-Object System.Drawing.Size(300,200)

# Button 1 for Printer 1
$button1 = New-Object System.Windows.Forms.Button
$button1.Location = New-Object System.Drawing.Point(10,10)
$button1.Size = New-Object System.Drawing.Size(100,23)
$button1.Text = "Install Printer 1"
$button1.Add_Click({
    $powershell = [PowerShell]::Create().AddScript({
        # Add your printer installation command here for Printer 1
        "Installing Printer 1..."
        for ($i = 1; $i -le 100; $i++ ) {
    Write-Progress -Activity "Search in Progress" -Status "$i% Complete:" -PercentComplete $i
    Start-Sleep -Milliseconds 250
}
    })
    $powershell.Runspace = $runspace
    $powershell.BeginInvoke()
})
$form.Controls.Add($button1)

# Button 2 for Printer 2
$button2 = New-Object System.Windows.Forms.Button
$button2.Location = New-Object System.Drawing.Point(150,10)
$button2.Size = New-Object System.Drawing.Size(100,23)
$button2.Text = "Install Printer 2"
$button2.Add_Click({
    $powershell = [PowerShell]::Create().AddScript({
        # Add your printer installation command here for Printer 2
        "Installing Printer 2..."
        for ($i = 1; $i -le 100; $i++ ) {
    Write-Progress -Activity "Search in Progress" -Status "$i% Complete:" -PercentComplete $i
    Start-Sleep -Milliseconds 250
}
    })
    $powershell.Runspace = $runspace
    $powershell.BeginInvoke()
})
$form.Controls.Add($button2)

# Show the Form
$form.ShowDialog()

# Close the Runspace when done
$runspace.Close()
