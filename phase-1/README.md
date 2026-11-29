# Phase 1 - Active Directory

## Environment

## Virtual Machine
| Setting | DC01 | CLIENT01 |
|---|---|---|
| Role | Domain controller | Domain-joined employee computer |
| Operating System | Windows Server 2022 Standard Evaluation (Desktop Experience) | Windows 11 Enterprise Evaluation |
| Processors | 2 | 2 |
| Disk | 80 GB | 64 GB |

## Network
| Setting | DC01 | CLIENT01 |
|---|---|---|
| Adapter 1 | NAT | NAT |
| Adapter 2 | LAN segment labnet | LAN segment labnet |
| IP | 10.0.0.10 | 10.0.0.20 |
| Subnet mask | 255.255.255.0 | 255.255.255.0 |
| DNS | 10.0.0.10 | 10.0.0.10 |

## Domain
| Property | Detail | 
|---|---|---|
| Company(made up) | Fairfax Industries |
| Domain name | fairfax.local |
| NetBIOS name | FAIRFAX |
| Forest | one forest & one domain |
| Username rule | Lowercase. Single names stay as they are (haze, ivy). Two-word names are joined with a dot (deadman.danny, lady.geist, mo.krill). A leading "The" is dropped (doorman). Symbols such as & are dropped. |

![CLIENT01 joined to the domain](phase-1/screenshots/client01.png)

## Design decisions
The main OU's consist of Computers, Disabled Users, Groups, and Users. Separated Users and Computers because Group Policy Objects have different settings for user and computer configurations, so we want to prevent a messy set of configurations and possible problems arising from it. 

Access works through the AGDLP model ( Accounts -> Global Groups -> Domain Local Groups -> Permissions), which is a Microsoft best practice for managing permissions in an Active Directory. By adhering to the principle of least privilege, we want to always avoid assigning permissions directly to an Account. Global groups are groups that are  usually organized based on job role or department, we place our Accounts into these Global Groups. Domain Local Groups are made for specific resources and manages different access levels, we then nest Global Groups inside of Domain Local Groups. Permissions are the actual access rights that we assign to Domain Local Groups on resources like file shared (read, view folder content, read and execute, write, modify, and full control).

As for our scripts
Joiner:

Mover:

Leaver:


[Organizational unit layout, how access works through groups, username rule, why the script checks before creating. One short paragraph each.]

![Organizational unit tree](phase-1/screenshots/ou-tree.png)
![Group chain](phase-1/screenshots/group-dl.png)

## Implementation steps

1. VMware and Windows ISO installation and configuration setup
2. Renaming of Windows Server 2022 to DC01, configuration of static IP and DNS
3. Installation of Active Directory Domain Services
4. DC01 promoted to a domain controller for fairfax.local
5. Renaming of Windows 11 to CLIENT01, configuration of static IP and DNS
6. ping 10.0.0.10 and nslookup fairfax.local succeed from CLIENT01
7. CLIENT01 joined to the domain
8. Built the Organizational unit structure (
9. Group using AGDLP (account, global group, domain local group, permission)
10. Group Policy Object (GPO) linked and verified with gpresult /r
11. Joiner, mover, leaver script written and tested


## Testing and results
Was able to successfully apply domain local group permissions to a shared folder and separated haze(different department) from accessing the folder while abrams(in Finance) can access it.
[What you tested and what happened: share test, dry runs, second runs, Group Policy Object.]
![Share test](phase-1/screenshots/haze.png)
![Share test](phase-1/screenshots/abrams.png)

The joiner script reading a csv file and adding users to departments and skipping if the user already exists.
![Script log](phase-1/screenshots/joiner-log.png)

Successful application of Group Policies.
![gpresult output](phase-1/screenshots/gpresult.png)

## Problems and troubleshooting
| Symptom | Cause | Fix |
|---|---|---|

| [Error or behavior] | [Why] | [What you did] |

## Security considerations
When users move departments, you have to always consider upholding the principle of least privilege, that is why access is granted through groups. For user accounts that will leave, generally it should be disabled first before being moved out of a group to prevent any possible sign-ins, but it is still a must for their permissions to be revoked. Generally for scripts that run around edge cases, it is crucial that it has the proper guardrails that prevent it from changing anything outside the cases it was written for, because matters around access should be explicit.

## Lessons learned and next steps
- [Lesson 1]
- [Lesson 2]
- [Lesson 3]

Next: Phase 2, Microsoft Entra ID.
