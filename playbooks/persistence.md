# Playbook: persistence (Run keys and scheduled tasks)

Applies to: `LAB T1547.001 Registry Run key value set` and `LAB T1053.005 Scheduled task created with schtasks`.

## Triage questions

1. What exactly was added: registry value name and data, or task name, trigger and action?
2. Which process made the change (`process.name`, `process.command_line`) and who is its parent?
3. Which user context: HKCU (one user) or HKLM / SYSTEM task (whole machine)?
4. Does the target file exist? Is it signed, and where does it live (`AppData`, `Temp`, `ProgramData`, `Users\Public` are higher risk)?
5. Was a software install or update running at the same time?
6. Is the same value or task name present on other hosts?

## Evidence to capture

- Alert ID, `host.name`, `user.name`, `@timestamp`.
- Run key: `registry.path`, `registry.value`, `registry.data.strings`.
- Scheduled task: full `schtasks` command line, task name, `/TR` action, `/SC` trigger, run-as account.
- Hash and signature of the target file if it exists.
- Process tree around the change.

Commands to confirm on the endpoint (read-only):

```powershell
Get-ItemProperty 'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run'
Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run'
schtasks /Query /TN "<TASK NAME>" /V /FO LIST
```

## Severity guide

| Condition | Severity |
|---|---|
| Signed vendor binary in Program Files, made by its installer | Low |
| Unsigned or missing target, user-writable path, no clear installer | Medium |
| Target is a script interpreter with encoded or download arguments, or task runs as SYSTEM / highest | High |
| Persistence plus other alerts (encoded PowerShell, failed logons, malware) on the same host | Critical, escalate immediately |

## Close as false positive when

- The change was made by a known installer or updater and the target is a signed vendor binary in a protected path.
- The activity matches a documented test (for this lab: scenarios 03 and 04) and cleanup was confirmed.

## Escalate to L2 when

- The target is in a user-writable path and unsigned, or points at `powershell.exe`, `cmd.exe`, `mshta.exe`, `rundll32.exe` or `regsvr32.exe` with arguments.
- The task runs as SYSTEM or with highest privileges and you cannot tie it to a change request.
- The same persistence appears on more than one host.
- Any other alert on the host in the last 24 hours.

Do not delete the key or task yourself unless the runbook for your team says L1 may. Record it and escalate.
