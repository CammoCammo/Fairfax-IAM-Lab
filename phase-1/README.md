# Phase 1 - Active Directory

## Objective
Build an Active Directory (AD) lab to learn how it is set up and how security is applied through it.

## Environment

### Virtual Machines
| Setting | DC01 | CLIENT01 |
|---|---|---|
| Role | Domain controller | Domain-joined employee computer |
| Operating System | Windows Server 2022 Standard Evaluation (Desktop Experience) | Windows 11 Enterprise Evaluation |
| Processors | 2 | 2 |
| Disk | 80 GB | 64 GB |

### Network
| Setting | DC01 | CLIENT01 |
|---|---|---|
| Adapter 1 | NAT (Network Address Translation) | NAT (Network Address Translation) |
| Adapter 2 | LAN segment `labnet` | LAN segment `labnet` |
| IP address (Internet Protocol) | `10.0.0.10` | `10.0.0.20` |
| Subnet mask | `255.255.255.0` | `255.255.255.0` |
| DNS server (Domain Name System) | `10.0.0.10` | `10.0.0.10` |

### Domain
| Property | Detail |
|---|---|
| Company | Fairfax Industries (fictional) |
| Domain name | `fairfax.local` |
| NetBIOS name | `FAIRFAX` |
| Forest | One forest and one domain |
| Username rule | Lowercase. Single names stay as they are (`haze`, `ivy`). Two-word names are joined with a dot (`deadman.danny`, `lady.geist`, `mo.krill`). A leading "The" is dropped (`doorman`). Symbols such as `&` are dropped. |

![CLIENT01 joined to the domain](screenshots/client01.png)

## Design decisions
The main organizational units (OUs) are Computers, Disabled Users, Groups, and Users. Users and Computers are separate because Group Policy Objects (GPOs) have different settings for user and computer configurations, so keeping them apart prevents a messy set of configurations and the problems that could come from it.

Access works through the account, global group, domain local group, permission (AGDLP) model, which is a Microsoft best practice for managing permissions in Active Directory. By adhering to the principle of least privilege, we avoid assigning permissions directly to an account. Global groups are usually organized by job role or department, and we place accounts into them. Domain local groups are made for specific resources and manage different access levels, and we nest global groups inside domain local groups. Permissions are the actual access rights (read, view folder content, read and execute, write, modify, and full control) that we assign to domain local groups on resources like file shares.

Example: `abrams` was added to `GG-Finance`, which was added to `DL-FinanceShare-Modify`, which has Modify on `\\DC01\Finance`.

![Organizational unit tree](screenshots/ou-tree.png)
![Group chain](screenshots/group-dl.png)

### Scripts
[JML Scripts](./scripts)

**Joiner**
- First, check if the department exists, so the script can skip and log the row instead of failing.
- Second, check if the user exists, to avoid an error from creating a duplicate user.
- Lastly, create the user, place them in their department, and add them to their global group.

**Mover**
- First, check if the department exists.
- Second, check if the person being moved exists.
- Third, check if the person is already in the department.
- Lastly, remove them from their old global group, move them to their new department, and add them to the new department's global group.
- Leaving the old group first fails closed: if the script crashes, the account has too little access instead of too much.

**Leaver**
- First, check if the user exists.
- Second, check if the user is already in the Disabled Users OU.
- Lastly, disable the account, remove it from its global groups, and move it to the Disabled Users OU.
- Disabling first blocks new sign-ins and limits unauthorized access.
- Moving the account to Disabled Users is the last action because the script treats an account in that OU as finished and skips it.
- If the move came earlier and the script failed midway, the account would sit in Disabled Users with its permissions intact, and a rerun would skip it. With the move last, a crash leaves the account in its old OU, so a rerun finishes the job.

All three scripts log every action, so errors can be traced and results verified.

## Implementation steps

1. Installed VMware and set up the virtual machines from Windows ISO files
2. Renamed Windows Server 2022 to `DC01` and configured a static IP address and DNS
3. Installed Active Directory Domain Services
4. Promoted `DC01` to a domain controller for `fairfax.local`
5. Renamed Windows 11 to `CLIENT01` and configured a static IP address and DNS
6. Confirmed `ping 10.0.0.10` and `nslookup fairfax.local` succeed from `CLIENT01`
7. Joined `CLIENT01` to the domain
8. Built the OU structure
9. Applied the AGDLP model to a file share
10. Wrote and tested the joiner, mover, and leaver scripts
11. Linked a GPO to the Workstations OU and verified it with `gpresult /r`

## Testing and results
`abrams` (Finance) opened the share and `haze` (Sales) was denied, which shows access comes through the group chain.

![haze is denied access to the share](screenshots/haze.png)
![abrams opens the share](screenshots/abrams.png)

The joiner script created 13 accounts and skipped 2 accounts made by hand before the script. A second run skipped all 15 accounts. Six more employees were added later, bringing the total to 21.

![Joiner log](screenshots/joiner-log.png)

The mover script moved `yamato` from HR to Finance and `bebop` from Sales to IT.

![Mover log](screenshots/mover-log.png)

The leaver script disabled `shiv` and `mo.krill`, removed them from their groups, and moved them to Disabled Users.

![Leaver log](screenshots/leaver-log.png)

`CLIENT01` in the Workstations OU received the Workstation Sign-in Notice GPO, confirmed with `gpresult`.

![gpresult output](screenshots/gpresult.png)

## Problems and troubleshooting
| Symptom | Cause | Fix |
|---|---|---|
| `New-ADUser` failed with: The password does not meet the length, complexity, or history requirement of the domain. Rerunning it gave: The specified account already exists. `Enable-ADAccount` then failed with the same password error. | The temporary password was too weak. Active Directory (AD) creates the account first and then fails while setting the password, so a disabled account with no password was left behind. An account cannot be enabled until it has a valid password. | Reset the password with `Set-ADAccountPassword -Reset` using a strong password, then `Set-ADUser -ChangePasswordAtLogon $true` (the reset clears that flag), then `Enable-ADAccount`. The joiner script must check whether an account exists before creating it. |
| `New-ADUser` failed for the account `seven`: The password does not meet the length, complexity, or history requirement of the domain. The 12 accounts before it were created. | The lab password contained the user's name `Seven`. `-WhatIf` does not test passwords, so the dry run passed. | Chose a new lab password containing none of the usernames or first names, restored the snapshot, and reran. 13 accounts were created. |
| The log said created and added to for every row, even when `Add-ADGroupMember` failed. | No error handling. Most Active Directory errors do not stop a script on their own. | Put the commands in `try` and `catch` with `-ErrorAction Stop`. A failed row now logs Failed for, the username, and the error text. Checked in a dry run. |
| `haze` was in no department group and the script skipped her. | She was created by hand before the script, and the script skips existing accounts. | Added her to `GG-Sales` manually. The script does not repair existing accounts, so access stays a person's decision. |
| `Mover.ps1`: the check for already in the department could never fire. | The new department was compared inside single quotes, so PowerShell compared against literal text. | Compared against `$row.newdepartment` with no quotes. Confirmed with `mina`, who was already in HR. |

## Security considerations
Access is granted through groups to uphold the principle of least privilege. When a user moves departments, the person leaves the old group and joins the new one, so no old access remains. A leaver's account is disabled first, which blocks new sign-ins, and then removed from its groups, which revokes access. A script that handles edge cases needs guardrails that prevent it from changing anything outside the cases it was written for, because access matters should be explicit.

## Lessons learned and next steps
- `-WhatIf` never sends the change to the domain controller, so it cannot check server rules such as password complexity. A real run then broke midway and left a half-made, disabled account.
- The script skips existing accounts, so a hand-made account like `haze` is never fixed. I check existing accounts' groups separately.
- A log is only honest if the script stops on errors, so it never records a success that didn't happen.
- Single quotes keep text literal, while double quotes expand variables.
- I order steps so a failure leaves too little access, not too much.

Next: Phase 2, Microsoft Entra ID.
