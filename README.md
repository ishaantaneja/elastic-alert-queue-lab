# elastic-alert-queue-lab

Local SOC L1 lab: Elastic Security with a Windows endpoint, five Atomic Red Team scenarios mapped to MITRE ATT&CK, KQL detection rules, triage playbooks, a phishing checklist, ServiceNow ticket templates and shift-handoff notes, with escalation steps to L2.

These are files and templates; they have not yet been run by the author.

## Stack

- Elastic Security 8.19.26, self-managed Basic, single node (Elasticsearch, Kibana, Fleet Server) in Docker Compose
- Elastic Defend via Elastic Agent and Fleet
- Sysmon on a Windows 11 Enterprise evaluation VM (VirtualBox)
- Atomic Red Team (Invoke-AtomicRedTeam)
- ServiceNow Personal Developer Instance, or a Markdown ticket log

## Layout

| Path | Contents |
|---|---|
| `elastic/` | `docker-compose.yml`, `kibana.yml`, `.env.example`, host notes |
| `endpoint/` | Sysmon config and PowerShell install scripts |
| `scenarios/` | Five ATT&CK scenarios with commands and cleanup |
| `detections/` | Importable rules in KQL (Kibana Query Language, not Microsoft Kusto) and a triage query sheet |
| `playbooks/` | Brute force, encoded PowerShell, persistence, phishing report |
| `phishing/` | Checklist and three synthetic `.eml` samples |
| `servicenow/` | Ticket templates, priority table, sample SLA, field CSV |
| `handoff/` | Shift-handoff and case-note templates |

Start with [RUN.md](RUN.md).

## Tests

```bash
python3 -m unittest discover -s tests -v
```

## License

MIT
