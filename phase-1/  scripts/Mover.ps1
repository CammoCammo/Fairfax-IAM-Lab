$csvpath ="C:/Scripts/movers.csv"
$logpath = "C:/Scripts/moverlogs.txt"
$baseou = "OU=Users,OU=Fairfax,DC=fairfax,DC=local"

$rows = Import-Csv $csvpath

foreach ($row in $rows) {
    $ou = "OU=$($row.newdepartment),$baseou"
    $found = Get-ADOrganizationalUnit -Filter "DistinguishedName -eq '$ou'"
    if (-not $found) {
        Write-Host "skipped: $($row.username) from $ou"
        Add-Content -Path $logpath -Value "$(Get-Date) skipped: $($row.username) from $ou as the department doesn't exist"
        continue
    }

    $exists = Get-ADUser -Filter "SamAccountName -eq '$($row.username)'"
    if (-not $exists) {
        Write-Host "skipped: $($row.username)"
        Add-Content -Path $logpath -Value "$(Get-Date) skipped: $($row.username) because the account doesn't exist"
        continue
    }

    $dn = (Get-ADUser $row.username).DistinguishedName
    $parts = $dn -split ","
    $olddept = $parts[1] -replace "OU=", ""

    if ($olddept -eq $($row.newdepartment)) {
        Write-Host "$($row.username) is already in $($row.newdepartment)"
        Add-Content -Path $logpath -Value "$(Get-Date) skipped: $($row.username) because the account is already in the department"
        continue
    }
    try {
    Remove-ADGroupMember -Identity GG-$olddept -Members $row.username -Confirm:$false -ErrorAction Stop
    Add-Content -Path $logpath -Value "$(Get-Date) $($row.username) has left GG-$($olddept)" 
    Move-ADObject -Identity $dn -TargetPath $ou -ErrorAction Stop
    Add-Content -Path $logpath -Value "$(Get-Date) $($row.username) has been moved to $($row.newdepartment)"
    Add-ADGroupMember -Identity GG-$($row.newdepartment) -Members $row.username -ErrorAction Stop
    Add-Content -Path $logpath -Value "$(Get-Date) $($row.username) has been added to the GG-$($row.newdepartment)"

    }
    catch {
        Write-Host "Failed: $($row.username)"
        Add-Content -Path $logpath -Value "$(Get-Date) Failed for $($row.username) $($_.Exception.Message)"
    }    
}
