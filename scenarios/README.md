# Scenarios

Five benign, reversible Atomic Red Team tests, one per detection rule. Test numbers and GUIDs were checked against `redcanaryco/atomic-red-team` (master, commit a0e3f9b, 2 Dec 2026). Atomic test numbers can shift when tests are added upstream, so every command also gives the test GUID. If the number and the name in `-ShowDetailsBrief` disagree, use `-TestGuids`.

> **Safety first**
> - Run these only on the Windows 11 evaluation VM, never on your own laptop or a work machine.
> - Take a VirtualBox snapshot named `clean-before-scenarios` before the first test and restore it whenever something looks wrong.
> - Use a host-only network (plus NAT only while downloading tools). Disconnect the NAT adapter before running tests.
> - Run each test, collect the evidence, then run its cleanup before starting the next one.

| # | ATT&CK | Atomic test | GUID | Command | Expected alert | Cleanup |
|---|---|---|---|---|---|---|
| 01 | T1110.001 Password Guessing | T1110.001 test 1, Brute Force Credentials of single Active Directory domain users via SMB | 09480053-2f98-4854-be6e-71ae5f672224 | `Invoke-AtomicTest T1110.001 -TestNumbers 1 -InputArgs @{user="labuser"}` | LAB T1110.001 Repeated failed logons for one user on one host | delete `passwords.txt`; remove `labuser` at the end |
| 02 | T1059.001 PowerShell | T1059.001 test 15, ATHPowerShellCommandLineParameter -EncodedCommand parameter variations | 86a43bad-12e3-4e85-b97c-4d5cf25b95c3 | `Invoke-AtomicTest T1059.001 -TestNumbers 15` | LAB T1059.001 PowerShell started with an encoded command | none needed |
| 03 | T1547.001 Registry Run Keys | T1547.001 test 1, Reg Key Run | e55be3fd-3521-4610-9d1a-e210e42dcf05 | `Invoke-AtomicTest T1547.001 -TestNumbers 1` | LAB T1547.001 Registry Run key value set | `Invoke-AtomicTest T1547.001 -TestNumbers 1 -Cleanup` |
| 04 | T1053.005 Scheduled Task | T1053.005 test 2, Scheduled task Local | 42f53695-ad4a-4546-abb6-7d837f644a71 | `Invoke-AtomicTest T1053.005 -TestNumbers 2` | LAB T1053.005 Scheduled task created with schtasks | `Invoke-AtomicTest T1053.005 -TestNumbers 2 -Cleanup` |
| 05 | T1087.001 Local Account | T1087.001 test 8, Enumerate all accounts on Windows (Local) | 80887bec-5a9b-4efc-a81d-f83eb2eb32ab | `Invoke-AtomicTest T1087.001 -TestNumbers 8` | LAB T1087.001 Local account discovery commands | none needed (read-only) |

Why T1110.001 and T1087.001: T1110 and T1087 have no Windows atomics at the parent level. Password Guessing (T1110.001) and Local Account (T1087.001) are the sub-techniques that run on a standalone VM without a domain.

Before each test:

```powershell
Invoke-AtomicTest <Technique> -TestNumbers <n> -ShowDetailsBrief
Invoke-AtomicTest <Technique> -TestNumbers <n> -CheckPrereqs
```

Detailed steps: `01-T1110.001-failed-logons.md` to `05-T1087.001-account-discovery.md`.
