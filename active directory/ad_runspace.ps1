$script:SyncHashTable = [Hashtable]::Synchronized(@{Exited = $false})

	
	$RunSpace = [RunspaceFactory]::CreateRunspace()
	$RunSpace.ApartmentState = "STA"
	$RunSpace.ThreadOptions = "ReuseThread"	
	$RunSpace.Open()
	$RunSpace.SessionStateProxy.SetVariable("SyncHashTable", $script:SyncHashTable)
	$PowerShellCmd = [PowerShell]::Create().AddScript({
			[reflection.assembly]::LoadWithPartialName("System.Windows.Forms") | Out-Null
			[reflection.assembly]::LoadWithPartialName("System.Drawing") | Out-Null

			#region Form Controls
			$script:SyncHashTable.Button1_Click = {
				#TODO: Place custom script here
                $a = ipconfig /all|Out-String
                $script:SyncHashTable.TextBox1.Clear()
				$script:SyncHashTable.TextBox1.Text = $script:SyncHashTable.TextBox1.Text + 'Input was:' + $a
				
				#$script:SyncHashTable.process.StandardInput.WriteLine("`n") # Simulate 'Enter' keypress
				#$script:SyncHashTable.TextBox1.Select($script:SyncHashTable.TextBox1.Text.Length, 0)
				#$script:SyncHashTable.TextBox1.ScrollToCaret()
			}
                
            $script:SyncHashTable.Button2_Click = {
     $RunSpace2 = [RunspaceFactory]::CreateRunspace()
	$RunSpace2.ApartmentState = "STA"
	$RunSpace2.ThreadOptions = "ReuseThread"
	
	$RunSpace2.Open()
	$RunSpace2.SessionStateProxy.SetVariable("SyncHashTable", $script:SyncHashTable)
	$PowerShellCmd2 = [PowerShell]::Create().AddScript({
			[reflection.assembly]::LoadWithPartialName("System.Windows.Forms") | Out-Null
			[reflection.assembly]::LoadWithPartialName("System.Drawing") | Out-Null                     
                        Add-Type -AssemblyName System.Windows.Forms
                        Add-Type -AssemblyName System.Drawing
                        $form = New-Object System.Windows.Forms.Form
                        $form.Text = 'Opcje Wyszukiwania'
                        $form.FormBorderStyle = "FixedDialog"
                        $form.Size = New-Object System.Drawing.Size(400,350)
                        $form.StartPosition = 'CenterScreen'
                        $OKButton = New-Object System.Windows.Forms.Button
                        $OKButton.Location = New-Object System.Drawing.Point(55,220)
                        $OKButton.Size = New-Object System.Drawing.Size(105,43)
                        $OKButton.Text = 'OK'                       
                        $OKButton.DialogResult = [System.Windows.Forms.DialogResult]::OK
                        $form.AcceptButton = $OKButton
                        $form.Controls.Add($OKButton)
                        $CancelButton = New-Object System.Windows.Forms.Button
                        $CancelButton.Location = New-Object System.Drawing.Point(190,220)
                        $CancelButton.Size = New-Object System.Drawing.Size(105,44)
                        $CancelButton.Text = 'Cancel'
                        $CancelButton.DialogResult = [System.Windows.Forms.DialogResult]::Cancel
                        $form.CancelButton = $CancelButton
                        $form.Controls.Add($CancelButton)         
                        $label = New-Object System.Windows.Forms.Label
                        $label.Location = New-Object System.Drawing.Point(10,20)
                        $label.Size = New-Object System.Drawing.Size(280,20)
                        $label.Text = 'Wybierz opcje szukania:'
                        $form.Controls.Add($label)
                        $listBox = New-Object System.Windows.Forms.Listbox
                        $listBox.Location = New-Object System.Drawing.Point(10,40)
                        $listBox.Size = New-Object System.Drawing.Size(360,180)
                        $listBox.Font = 'courier,12'                       
                        $listBox.SelectionMode = 'MultiExtended'                       
                        [void] $listBox.Items.Add('[1] Data waznosci konta')
                        [void] $listBox.Items.Add('[2] Data stworzenia konta')
                        [void] $listBox.Items.Add('[3] Data ostatniej modyfikacji')
                        [void] $listBox.Items.Add('[4] Data ostatniej zmiany hasla')
                        [void] $listBox.Items.Add('[5] Data - niepoprawne haslo')
                        [void] $listBox.Items.Add('[6] Data - ostatnie logowanie')                                               
                        $form.Controls.Add($listBox)
                        $form.Topmost = $true
                        $result = $form.ShowDialog()
                        if ($result -eq [System.Windows.Forms.DialogResult]::OK)
                        {
                            $Global:x = $listBox.SelectedItems
                            if($Global:x.Count -eq 0){break;}

                        }
                         $NewList = @()
                         $NewList+=@{n='Nazwa uzytkownika';e={$_.Name}}
                             foreach($file in $x){
                                    if($file -eq '[1] Data waznosci konta'){                                        
                                        $NewList+='AccountExpirationDate'}
                                    if($file -eq '[2] Data stworzenia konta') {
                                        $NewList+='created'
                                    } 
                                    if($file -eq '[3] Data ostatniej modyfikacji'){
                                        $NewList+='Modified'
                                    }
                                    if($file -eq '[4] Data ostatniej zmiany hasla'){
                                        $NewList+='PasswordLastSet'
                                    }
                                    if($file -eq '[5] Data - niepoprawne haslo'){
                                        $NewList+=@{n='Ilosc - Nieprawidlowe haslo';e={[int]$_.BadLogonCount}}
                                    }
                                    if($file -eq '[6] Data - ostatnie logowanie'){
                                        $to=[System.TimeZoneInfo]::Local.StandardName
                                        $NewList+=@{n='Data - ostatnie logowanie'
                                        e={if($_.LastLogonDate -eq $null){
                                            'Jeszcze nie zalogowany'
                                        }else{
                                        
                                        [System.TimeZoneInfo]::ConvertTimeBySystemTimeZoneId( [datetime]$_.LastLogonDate, $to )}}
                                    }
                                    }
                                  
                                   
                                    
                                                                                                              
                                }                            
                                   
                                    
            
                               
                        if($NewList.Length -eq 0){
                            break;
                        }elseif($result -eq [System.Windows.Forms.DialogResult]::Cancel)
                        {break;exit;}
                     else
                        {
                    $init = [initialsessionstate]::CreateDefault()
                    $runspace2 = [runspacefactory]::CreateRunspace($init)
                    $runspace2.ApartmentState = 'STA'
                    $runspace2.Open()                   
                    $powershell2 = [powershell]::Create()
                    $powershell2.Runspace = $runspace2                   
                    $runspace2.SessionStateProxy.SetVariable("SyncHashTable", $script:SyncHashTable)
                    $runspace2.SessionStateProxy.SetVariable("NewList",$NewList)                
                    $powershell2.AddScript({
                            
                      $result = Get-ADUser -Filter * -Properties * | select $NewList|FL -GroupBy "Nazwa uzytkownika"
                            return $result      

                    })
                    $AsyncObj = $powershell2.BeginInvoke()
                     while($AsyncObj.IsCompleted -contains $false){}
                    $Data = $powershell2.EndInvoke($AsyncObj)
                    $Data = $Data| Out-String
                    
                    $script:SyncHashTable.TextBox1.Clear()
                    foreach($d in $Data){
                   $script:SyncHashTable.TextBox1.Text += $d 
                   
                    }
                    $powershell2.Dispose()
                    $runspace2.Dispose()
            }
        
                
                                 
            
            })
                $PowerShellCmd2.Runspace = $RunSpace2
	            $PowerShellCmd2.BeginInvoke()
}

            $script:SyncHashTable.Button3_Click = {
                [void][Reflection.Assembly]::LoadWithPartialName('Microsoft.VisualBasic')
                 $title = 'Szukaj Uzytkownika Domenowego'
                 $msg = 'Podaj nazwe szukanego Uzytkownika:'
                 $text = [Microsoft.VisualBasic.Interaction]::InputBox($msg, $title)

                $find = Get-ADUser -Filter ('Name -like "*{0}*"' -f $text)| FT Name,SamAccountName -A
                $f = $find|Out-String
                $script:SyncHashTable.TextBox1.Text = $f  
            }



			$script:SyncHashTable.Form1 = New-Object System.Windows.Forms.Form
			$script:SyncHashTable.TextBox1 = New-Object System.Windows.Forms.RichTextBox
			$script:SyncHashTable.InitialFormWindowState = New-Object System.Windows.Forms.FormWindowState
			$script:SyncHashTable.Form1.FormBorderStyle = "FixedDialog"
			$script:SyncHashTable.System_Drawing_Size = New-Object System.Drawing.Size
			$script:SyncHashTable.System_Drawing_Size.Height = 480
			$script:SyncHashTable.System_Drawing_Size.Width = 790
			$script:SyncHashTable.Form1.ClientSize = $script:SyncHashTable.System_Drawing_Size
			$script:SyncHashTable.Form1.DataBindings.DefaultDataSourceUpdateMode = 0
			$script:SyncHashTable.Form1.Name = "Form1"
			$script:SyncHashTable.Form1.Text = "Runspace Menu"
			
			$script:SyncHashTable.TextBox1.Anchor = 15
            $script:SyncHashTable.TextBox1.BorderStyle = "FixedDialog"
			$script:SyncHashTable.TextBox1.DataBindings.DefaultDataSourceUpdateMode = 0
			$script:SyncHashTable.System_Drawing_Point = New-Object System.Drawing.Point
			$script:SyncHashTable.System_Drawing_Point.X = 12
			$script:SyncHashTable.System_Drawing_Point.Y = 48
			$script:SyncHashTable.TextBox1.Location = $script:SyncHashTable.System_Drawing_Point
			$script:SyncHashTable.TextBox1.Name = "TextBox1"
			$script:SyncHashTable.System_Drawing_Size = New-Object System.Drawing.Size
			$script:SyncHashTable.System_Drawing_Size.Height = 350
			$script:SyncHashTable.System_Drawing_Size.Width = 766
			$script:SyncHashTable.TextBox1.Size = $script:SyncHashTable.System_Drawing_Size
			$script:SyncHashTable.TextBox1.TabIndex = 0
            $script:SyncHashTable.TextBox1.Font = 'courier,12'
			$script:SyncHashTable.TextBox1.Text = "`n`t.Runspace Form do kwerendowania Domeny`n`t.ADUser - Szukaj usera AD po wlasciwoscich`n`t.Ipconfig - zwraca konfiguracje sieciowa`n`t.ADUser by name - wyszukaj uzytkownika domeny po nazwie"
				                          			
			$script:SyncHashTable.Button1 = New-Object System.Windows.Forms.Button        
			$script:SyncHashTable.System_Drawing_Point = New-Object System.Drawing.Point
			$script:SyncHashTable.System_Drawing_Point.X = 660
			$script:SyncHashTable.System_Drawing_Point.Y = 410
            $script:SyncHashTable.Button1.Anchor = 10
            $script:SyncHashTable.Button1.Size = New-Object System.Drawing.Size(119,59)
            $script:SyncHashTable.Button1.Font = 'courier,12'
			$script:SyncHashTable.Button1.Location = $script:SyncHashTable.System_Drawing_Point
			$script:SyncHashTable.Button1.Name = "Button1"
			$script:SyncHashTable.Button1.Text = "IpConfig"
	
			$script:SyncHashTable.Button2 = New-Object System.Windows.Forms.Button        
			$script:SyncHashTable.System_Drawing_Point = New-Object System.Drawing.Point
			$script:SyncHashTable.System_Drawing_Point.X = 520
			$script:SyncHashTable.System_Drawing_Point.Y = 410
            $script:SyncHashTable.Button2.Anchor = 10
            $script:SyncHashTable.Button2.Size = New-Object System.Drawing.Size(119,59)
            $script:SyncHashTable.Button2.Font = 'courier,12'
			$script:SyncHashTable.Button2.Location = $script:SyncHashTable.System_Drawing_Point
			$script:SyncHashTable.Button2.Name = "Button2"
			$script:SyncHashTable.Button2.Text = "ADUser by properties"
		
            $script:SyncHashTable.Button3 = New-Object System.Windows.Forms.Button         
            $script:SyncHashTable.System_Drawing_Point = New-Object System.Drawing.Point
			$script:SyncHashTable.System_Drawing_Point.X = 380
			$script:SyncHashTable.System_Drawing_Point.Y = 410
            $script:SyncHashTable.Button3.Anchor = 10
            $script:SyncHashTable.Button3.Size = New-Object System.Drawing.Size(119,59)
            $script:SyncHashTable.Button3.Font = 'courier,12'
			$script:SyncHashTable.Button3.Location = $script:SyncHashTable.System_Drawing_Point
			$script:SyncHashTable.Button3.Name = "Button3"
			$script:SyncHashTable.Button3.Text = "ADUser by name"


			
            $script:SyncHashTable.Form1.Controls.Add($script:SyncHashTable.Button1)	
            $script:SyncHashTable.Form1.Controls.Add($script:SyncHashTable.Button2)
            $script:SyncHashTable.Form1.Controls.Add($script:SyncHashTable.Button3)		
			$script:SyncHashTable.Form1.Controls.Add($script:SyncHashTable.TextBox1)
            $script:SyncHashTable.Form1.Controls.Add($script:SyncHashTable.Listbox1)
			$script:SyncHashTable.Button1.Add_Click($script:SyncHashTable.Button1_Click)
            $script:SyncHashTable.Button2.Add_Click($script:SyncHashTable.Button2_Click)
            $script:SyncHashTable.Button3.Add_Click($script:SyncHashTable.Button3_Click)		
			$script:SyncHashTable.InitialFormWindowState = $script:SyncHashTable.Form1.WindowState
			$script:SyncHashTable.Form1.ShowDialog() | Out-Null
			#endregion
		})
	
	$PowerShellCmd.Runspace = $RunSpace
	$PowerShellCmd.BeginInvoke()
