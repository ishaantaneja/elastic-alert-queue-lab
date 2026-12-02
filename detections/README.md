# Detection rules

`lab-rules.ndjson` holds five Elastic Security detection rules, one per scenario. Every query is written in **KQL, the Kibana Query Language** (`"language": "kuery"`). It is not Microsoft Kusto Query Language, and the syntax is different.

| File line | Rule | Type | ATT&CK | Index patterns |
|---|---|---|---|---|
| 1 | LAB T1110.001 Repeated failed logons for one user on one host | threshold (5 by host.name + user.name) | T1110.001 | logs-system.security-* |
| 2 | LAB T1059.001 PowerShell started with an encoded command | query | T1059.001 | logs-endpoint.events.process-*, logs-windows.sysmon_operational-* |
| 3 | LAB T1547.001 Registry Run key value set | query | T1547.001 | logs-endpoint.events.registry-*, logs-windows.sysmon_operational-* |
| 4 | LAB T1053.005 Scheduled task created with schtasks | query | T1053.005 | logs-endpoint.events.process-*, logs-windows.sysmon_operational-* |
| 5 | LAB T1087.001 Local account discovery commands | query | T1087.001 | logs-endpoint.events.process-*, logs-windows.sysmon_operational-* |

## Format

Each line is one rule object in the format the Security app reads and writes with **Rules > Import rules** (`POST /api/detection_engine/rules/_import`). It is not a Stack Management saved-objects export. The objects follow the 8.19 detection rule schema: `rule_id`, `type`, `language`, `query`, `index`, `risk_score`, `severity`, `threat` (MITRE ATT&CK tactic, technique and sub-technique), `from`, `interval`.

All rules import **disabled** (`"enabled": false`). Turn them on after the data views show events (RUN.md step 8).

## Import

Kibana > Security > Rules > Detection rules (SIEM) > Import rules > select `lab-rules.ndjson`.

Or from the host:

```bash
curl -s -u "elastic:$ELASTIC_PASSWORD" -H 'kbn-xsrf: true' \
  -F file=@detections/lab-rules.ndjson \
  http://127.0.0.1:5601/api/detection_engine/rules/_import
```

## Tuning notes

- `process.args` and `process.name` are keyword fields and match case-sensitively, so the rules list the common casings. If a rule does not fire, open Discover, find the event, and compare the exact value.
- The Run key rule uses a leading wildcard (`*\\Microsoft\\...`). In KQL a backslash is escaped as `\\`.
- Rule windows are `from: now-6m`, `interval: 5m`. A rule only sees events that arrive after it is enabled.
