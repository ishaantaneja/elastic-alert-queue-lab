# Classification and priority

## Category and subcategory

| Alert source | Category | Subcategory | Assignment group |
|---|---|---|---|
| Failed logons / brute force | Security | Account compromise attempt | SOC L1 |
| Encoded PowerShell / scripting | Security | Suspicious execution | SOC L1 |
| Run key / scheduled task | Security | Persistence | SOC L1 |
| Account discovery | Security | Reconnaissance / discovery | SOC L1 |
| Malware alert (Elastic Defend) | Security | Malware | SOC L1 |
| User-reported phishing | Security | Phishing | SOC L1 |

Escalated tickets move to assignment group `SOC L2` with a work note (see `work-note-template.md`).

## Impact and urgency

| Impact | Meaning |
|---|---|
| 1 - High | Privileged account, server, many users, or confirmed compromise |
| 2 - Medium | One user or workstation, compromise not confirmed |
| 3 - Low | No user or system affected yet, informational |

| Urgency | Meaning |
|---|---|
| 1 - High | Active or spreading, user interacted, data at risk now |
| 2 - Medium | Suspicious, not active right now |
| 3 - Low | Benign or test activity, can wait |

## Priority matrix (ServiceNow default style)

| Impact \ Urgency | 1 - High | 2 - Medium | 3 - Low |
|---|---|---|---|
| 1 - High | P1 Critical | P2 High | P3 Moderate |
| 2 - Medium | P2 High | P3 Moderate | P4 Low |
| 3 - Low | P3 Moderate | P4 Low | P5 Planning |

## Mapping from playbook severity

| Playbook severity | Typical impact / urgency | Priority |
|---|---|---|
| Critical | 1 / 1 | P1 |
| High | 2 / 1 or 1 / 2 | P2 |
| Medium | 2 / 2 | P3 |
| Low | 3 / 2 or 2 / 3 | P4 |
| Confirmed lab test or false positive | 3 / 3 | P5, close |
