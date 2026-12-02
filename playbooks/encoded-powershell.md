# Playbook: encoded PowerShell / suspicious scripting

Applies to: `LAB T1059.001 PowerShell started with an encoded command` and other alerts on script interpreters (`powershell.exe`, `pwsh.exe`, `cmd.exe`, `wscript.exe`, `cscript.exe`, `mshta.exe`).

## Triage questions

1. What is the full command line (`process.command_line`) and which switches are used (`-e`, `-enc`, `-NoProfile`, `-WindowStyle Hidden`, `-ExecutionPolicy Bypass`)?
2. What does the encoded part say once decoded? (Decode offline, never by running it.)
3. Who is the parent (`process.parent.name`) and grandparent? Office apps, browsers, `WmiPrvSE.exe` and `mshta.exe` as parents are more suspicious than an admin console.
4. Which user ran it and is that normal for this host?
5. Did the process make network connections, write files, or start child processes?
6. Has the same command line or hash been seen on other hosts?

## Decoding safely

PowerShell `-EncodedCommand` is base64 of UTF-16LE text. On the analyst machine, not the endpoint:

```powershell
[Text.Encoding]::Unicode.GetString([Convert]::FromBase64String('<BASE64>'))
```

Paste only the decoded text into the ticket, inside a code block, with URLs defanged (`hxxp`, `[.]`).

## Evidence to capture

- Alert ID, `host.name`, `user.name`, `process.pid`, `process.entity_id`.
- Full command line and decoded content.
- Parent and child process chain (Kibana: Analyze event).
- Network and file events from the same `process.entity_id`.
- Elastic Defend malware alerts on the same host in the same window.

## Severity guide

| Condition | Severity |
|---|---|
| Decoded script is benign and the parent is a known admin or management tool | Low |
| Decoded script is unclear, or parent is unusual, no network activity | Medium |
| Decoded script downloads content, disables security tools, or touches credentials | High |
| Script executed downloaded code, or malware alert on same host | Critical, escalate immediately |

## Close as false positive when

- The decoded content is a known, approved admin or management script and the parent matches.
- The activity matches a documented test (for this lab: scenario 02, decoded GUID matches the test output).

## Escalate to L2 when

- The decoded content contains a download cradle (`IEX`, `DownloadString`, `Invoke-WebRequest` to an external host), AMSI or Defender tampering, or credential access.
- The parent is an Office app, browser, or script host started from email or web content.
- Network connections to unknown external addresses follow.
- You cannot decode or explain the content within 15 minutes.
