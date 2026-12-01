# Phase 1 - Active Directory

## Objective
Build an Active Directory lab to learn about how it is set up and how security is applied through it. 

## Environment

### Virtual Machine
| Setting | DC01 | CLIENT01 |
|---|---|---|
| Role | Domain controller | Domain-joined employee computer |
| Operating System | Windows Server 2022 Standard Evaluation (Desktop Experience) | Windows 11 Enterprise Evaluation |
| Processors | 2 | 2 |
| Disk | 80 GB | 64 GB |

### Network
| Setting | DC01 | CLIENT01 |
|---|---|---|
| Adapter 1 | NAT | NAT |
| Adapter 2 | LAN segment labnet | LAN segment labnet |
| IP | 10.0.0.10 | 10.0.0.20 |
| Subnet mask | 255.255.255.0 | 255.255.255.0 |
| DNS | 10.0.0.10 | 10.0.0.10 |

### Domain
| Property | Detail | 
|---|---|
| Company | Fairfax Industries |
| Domain name | fairfax.local |
| NetBIOS name | FAIRFAX |
| Forest | one forest & one domain |
| Username rule | Lowercase. Single names stay as they are (haze, ivy). Two-word names are joined with a dot (deadman.danny, lady.geist, mo.krill). A leading "The" is dropped (doorman). Symbols such as & are dropped. |

![CLIENT01 joined to the domain](screenshots/client01.png)

## Design decisions
The main OU's consist of Computers, Disabled Users, Groups, and Users. Separated Users and Computers because Group Policy Objects have different settings for user and computer configurations, so we want to prevent a messy set of configurations and possible problems arising from it. 

Access works through the AGDLP model ( Accounts -> Global Groups -> Domain Local Groups -> Permissions), which is a Microsoft best practice for managing permissions in an Active Directory. By adhering to the principle of least privilege, we want to avoid assigning permissions directly to an Account. Global groups are groups that are  usually organized based on job role or department, we place our Accounts into these Global Groups. Domain Local Groups are made for specific resources and manages different access levels, we then nest Global Groups inside of Domain Local Groups. Permissions are the actual access rights(read, view folder content, read and execute, write, modify, and full control) that we assign to Domain Local Groups on resources like file shares.

Example:<br>
abrams was added to GG-Finance, which was added to DL-FinanceShare-Modify, which has Modify on \\DC01\Finance

![Organizational unit tree](screenshots/ou-tree.png)
![Group chain](screenshots/group-dl.png)

As for our scripts

Joiner:<br>

- First check if the department exists, non-existing departments will be skipped and log the row instead of failing<br>
- Second we check if the user exists to avoid an error from creating a duplicated user<br>
- Lastly we create the user and place them in their department, and then assign them to a Global Group. Of course, all the scripts listed here are logged to be able to track where an error could happen and verify whether the intended course of action happened.<br>


Mover:<br>
- First check if the department exists<br>
- Second check if the person being moved even exists<br>
- Third check if the person is already in the department<br>
- Lastly remove them from their Global Group, then move them to their new respective department and add them to the department's Global Group


Leaver:<br>
- First check if the user exists<br>
- Second check if the user is already in the Disabled Users OU<br>
- Lastly disable the account, remove them from the Global Groups they are in, then move them to the Disabled Users OU. It is important that we disable the account first to prevent future sign-ins and possible unauthorized access. It is also crucial that moving the user to the Disabled Users OU is the last course of action, the reason for this sequence of events is that the script first checks if an account is already placed in the Disabled Users OU, if the script possibly fails midway, we might leave an account in the Disabled Users OU without any of its permissions stripped, and rerunning the script will always skip the account just because it's already in the OU even while it remains active and hasn't had its permissions removed.<br>

## Implementation steps

1. VMware and Windows ISO installation and configuration setup
2. Renaming of Windows Server 2022 to DC01, configuration of static IP and DNS
3. Installation of Active Directory Domain Services
4. DC01 promoted to a domain controller for fairfax.local
5. Renaming of Windows 11 to CLIENT01, configuration of static IP and DNS
6. ping 10.0.0.10 and nslookup fairfax.local succeed from CLIENT01
7. CLIENT01 joined to the domain
8. Built the Organizational unit structure
9. Apply the AGDLP model on a file share
10. Joiner, mover, leaver script written and tested
11. Group Policy Object (GPO) linked and verified with gpresult /r


## Testing and results
Was able to successfully apply domain local group permissions to a shared folder and separated haze(different department) from accessing the folder while abrams(in Finance) can access it.

![haze is denied access to the share](screenshots/haze.png)
![abrams opens the share](screenshots/abrams.png)


The joiner script created 13 accounts and skipped 2 accounts(made prior to the script). The second run skipped all 15 accounts.

![Script log](screenshots/joiner-log.png)

The mover script moved yamato from HR to Finance, and bebop from Sales to IT.

![Script log](screenshots/mover-log.png)

The leaver script disabled shiv and mo.krill, removed from their groups, and moved them to Disabled Users.

![Script log](screenshots/leaver-log.png)


Successful application of Group Policies.

![gpresult output](screenshots/gpresult.png)

## Problems and troubleshooting
| Symptom | Cause | Fix |
|---|---|---|
| New-ADUser failed with: The password does not meet the length, complexity, or history requirement of the domain. Rerunning it gave: The specified account already exists. | The temporary password was too weak. AD creates the account first and then fails while setting the password, so a disabled account with no password was left behind. | Reset the password with Set-ADAccountPassword -Reset using a strong password, then Set-ADUser -ChangePasswordAtLogon $true (the reset clears that flag), then Enable-ADAccount. The joiner script must check whether an account exists before creating it. |
| Enable-ADAccount failed with the same password complexity error. | An account cannot be enabled until it has a valid password. A side effect from the first error. | Fixed the password first, then enabled the account. |
| New-ADUser failed for seven(a user): The password does not meet the length, complexity, or history requirement of the domain. The 12 accounts before it were created. | The lab password contained the user's name "Seven". -WhatIf does not test passwords, so the dry run passed. | Chose a new lab password containing none of the usernames or first names, restored the snapshot, and reran. 13 accounts were created. |
| The log said created and added to for every row, even when Add-ADGroupMember failed. | No error handling. Most Active Directory errors do not stop a script on their own.| Put the commands in try and catch with -ErrorAction Stop. A failed row now logs Failed for, the username, and the error text. Checked in a dry run. |
| haze was in no department group and the script skipped her. | She was created by hand before the script, and the script skips existing accounts. | Added her to GG-Sales manually. The script does not repair existing accounts, so access stays a person's decision. |
| Mover.ps1: the check for already in the department could never fire. | The new department was compared inside single quotes, so PowerShell compared against literal text. | Compared against $row.newdepartment with no quotes. Confirmed with mina, who was already in HR. |

## Security considerations
When users move departments, you have to always consider upholding the principle of least privilege, that is why access is granted through groups. For user accounts that will leave, it should be disabled first before being removed from its group to prevent new sign-ins, but it is still a must for their permissions to be revoked. For scripts that run around edge cases, it is crucial that it has the proper guardrails that prevent it from changing anything outside the cases it was written for, because matters around access should be explicit.

## Lessons learned
- -WhatIf never sends the change to the domain controller, so server rules such as password complexity are never checked. Domain controller is what actually compares the password with the policy, my script breaking midway is how I ended up with a half-made account that was just disabled
- Scripts will skip existing accounts, so a half finished user account made prior to the script will not be fixed. So we have to check these states separately.
- You can only trust a log if you have the proper exception handling that stops a script.
- Single quotes keep text literal while double quotes expands variables
- You have to be wary of making sure that when a script fails, the order of steps leaves too little access to the account instead of too much
