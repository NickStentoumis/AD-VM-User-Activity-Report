$Table = new-object system.data.datatable

[void]$Table.columns.add("MachineName")
[void]$Table.columns.add("AssociatedUser")
[void]$Table.columns.add("LastLogon")
[void]$Table.columns.add("LastLogonDate")
[void]$Table.columns.add("EventTime")

$OU = 'OU=VDI Production,OU=VirtualMachines,DC=yourdomain,DC=com'

# $VMs = Get-BrokerMachine -CatalogName "Win 10 for Admins" -MaxRecordCount 1000 `
# | select hostedmachinename, @{Label = "AssociatedUser"; Expression={$_.AssociatedUserNames}}, LastConnectionTime

# $VMs = Get-ADComputer -Filter * -SearchBase $OU | select Name, @{Name='LastLogon';Expression={[DateTime]::FromFileTime($_.LastLogon)}}, LastLogonDate
try
{
    $VMs = Get-ADComputer -Identity "V003500056A" -Properties * -ErrorAction Stop | select Name, @{Name='LastLogon';Expression={[DateTime]::FromFileTime($_.LastLogon)}}, LastLogonDate
}
catch
{
    Write-Host "Error Getting Computers From Active"
    Write-Host $_.exception.message
}
$adminUPN = Read-Host -Prompt "Enter UPN"
$adminPwd = Read-Host -AsSecureString -Prompt "Enter password for $adminUPN"
$creds = New-Object System.Management.Automation.PSCredential ($adminUPN, $adminPwd)

$VMName = ""
$User = ""
$LastLogon = ""
$LastLogonDate = ""
$EventTime = ""
$SecurityEvent = ""

$VMName = $VMs.Name
$SecurityEvent = Get-WinEvent -Credential $creds  -Computer $VMName -FilterHashtable @{Logname='Security';ID=4672} | Where-Object {-not(($_.Properties[0].Value -like  "S-1-5-18") -or ($_.Properties[0].Value -like  "S-1-5-19") -or ($_.Properties[0].Value -like  "S-1-5-20"))}`
  |select @{N='User';E={$_.Properties[1].Value}}, TimeCreated -First 10

foreach($Vm in $VMs)
{
    $VMName = $Vm.Name
    Write-Host $VMName

    try
    {
        $SecurityEvent = Get-WinEvent -Credential $creds  -Computer $VMName -FilterHashtable @{Logname='Security';ID=4672} -ErrorAction Stop `
        |Where-Object {-not(($_.Properties[0].Value -like  "S-1-5-18") -or ($_.Properties[0].Value -like  "S-1-5-19") -or ($_.Properties[0].Value -like  "S-1-5-20"))}`
        |select @{N='User';E={$_.Properties[1].Value}}, TimeCreated -First 1 

        $User = $SecurityEvent.User
        $EventTime = ($SecurityEvent.TimeCreated).ToString("MM/dd/yyyy")
    }
    catch
    {
        Write-Host "Error Getting Event From Event Viewer"
        Write-Host $_.exception.message -ForegroundColor Yell
    }

    $LastLogon = $Vm.LastLogon
    $LastLogonDate = $Vm.LastLogonDate

    $Table.rows.add($VMName, $User, $LastLogon, $LastLogonDate, $EventTime)

    $VMName = ""
    $User = ""
    $LastLogon = ""
    $LastLogonDate = ""
    $EventTime = ""
}

# $Table | Export-Csv -Path "C:\temp\VMs.csv" -NoTypeInformation -Encoding UTF8
$Table | Out-GridView


# $vm = Get-BrokerMachine -hostedmachinename "v003500053" -MaxRecordCount 1000 `
#| select hostedmachinename, @{Label = "AssociatedUser"; Expression={$_.AssociatedUserNames}}, LastConnectionTime

