$csvpath ="C:/Scripts/joiners.csv"
$logpath = "C:/Scripts/provisionlogs.txt"
$baseou = "OU=Users,OU=Fairfax,DC=fairfax,DC=local"
#pw variable and convertto-securestring just for testing "password" -asplaintext -force

$rows = Import-Csv $csvpath

foreach ($row in $rows) {
$ou = "OU=$($row.department),$baseou"
$found = Get-ADOrganizationalUnit -Filter "DistinguishedName -eq '$ou'"
if (-not $found) {
    Write-Host "skipped: $($row.username) from $ou"
    Add-Content -Path $logpath -Value "$(Get-Date) skipped: $($row.username) from $ou as the department doesn't exist"
    continue
    }
    
$exists = Get-ADUser -Filter "SamAccountName -eq '$($row.username)'"
if ($exists) {
    Write-Host "skipped: $($row.username)"
    Add-Content -Path $logpath -Value "$(Get-Date) skipped: $($row.username) because the account already exists"
    continue
    }

    try{
    New-ADUser -Name $($row.firstname) -SamAccountname $($row.username) -Path $ou -GivenName $($row.firstname) -UserPrincipalName "$($row.username)@fairfax.local" -AccountPassword $pw -Enabled $true -ChangePasswordAtLogon $true -ErrorAction Stop 
    Add-Content -Path $logpath -Value "$(Get-Date) $($row.username) created" 
    Add-ADGroupMember -Identity "GG-$($row.department)" -Members $row.username -ErrorAction Stop 
    Add-Content -Path $logpath -Value "$(Get-Date) $($row.username) added to GG-$($row.department)"
    } catch {
        Add-Content -Path $logpath -Value "$(Get-Date) Failed for $($row.username) $($_.Exception.Message)" 
    }
}
