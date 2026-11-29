$csvpath ="C:/Scripts/leavers.csv"
$logpath = "C:/Scripts/leaverlogs.txt"

$do = "OU=Disabled Users,OU=Fairfax,DC=fairfax,DC=local"

$rows = Import-Csv $csvpath

foreach ($row in $rows) {

    $exists = Get-ADUser -Filter "SamAccountName -eq '$($row.username)'"
    if (-not $exists) {
        Write-Host "skipped: $($row.username)"
        Add-Content -Path $logpath -Value "$(Get-Date) skipped: $($row.username) because the account doesn't exist"
        continue
    }

    $dn = (Get-ADUser $row.username).DistinguishedName

    if ($dn -like "*$do"){
        Write-Host "$($row.username) is already in Disabled Users"
        Add-Content -Path $logpath -Value "$(Get-Date) skipped: $($row.username) because the account is already in Disabled Users"
        continue
    }

    try{
    Disable-ADAccount -Identity $dn -ErrorAction Stop
    Add-Content -Path $logpath -Value "$(Get-Date) $($row.username) has been disabled"

    $CurrentGG = Get-ADPrincipalGroupMembership -Identity $row.username | Where-Object name -like "GG-*"

    foreach($Group in $CurrentGG){
        Remove-ADGroupMember -Identity $Group.Name -Members $row.username -Confirm:$false -ErrorAction Stop
        Add-Content -Path $logpath -Value "$(Get-Date) Removed $($row.username) from $($Group.name)"
    }

    Move-ADObject -Identity $dn -TargetPath $do -ErrorAction Stop
    Add-Content -Path $logpath -Value "$(Get-Date) $($row.username) has been moved to Disabled Users"
    }

    catch {
        Write-Host "Failed: $($row.username)"
        Add-Content -Path $logpath -Value "$(Get-Date) Failed for $($row.username) $($_.Exception.Message)"
    }
}
        
