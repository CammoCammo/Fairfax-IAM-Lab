# Fairfax Industries IAM Lab
Identity and Access Management lab for a fictional company, built with Active Directory and PowerShell.

## Objective
I built an Active Directory lab to learn more about how it is setup and how security is set through it. This project will undergo several phases where I learn different concepts of security and how the systems work.

## Environment

VM Software - VMware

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
| Company(made up) | Fairfax Industries |
| Domain name | fairfax.local |
| NetBIOS name | FAIRFAX |
| Forest | one forest & one domain |
| Username rule | Lowercase. Single names stay as they are (haze, ivy). Two-word names are joined with a dot (deadman.danny, lady.geist, mo.krill). A leading "The" is dropped (doorman). Symbols such as & are dropped. |



![CLIENT01 joined to the domain](phase-1/screenshots/client01.png)

## Design decisions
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
[What you tested and what happened: share test, dry runs, second runs, Group Policy Object.]

![Share test](phase-1/screenshots/haze.png)
![Share test](phase-1/screenshots/abrams.png)
![Script log](phase-1/screenshots/joiner-log.png)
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
