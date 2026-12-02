# KQL triage query sheet

These are **Kibana Query Language (KQL)** queries for Discover and Timeline in Kibana. They are not Microsoft Kusto Query Language queries and will not run in Microsoft tools.

Replace the values in angle brackets. Set the time window with the Kibana time picker, not inside the query.

## Time window

Start with 15 minutes either side of the alert `@timestamp`, then widen to 24 hours if you need history. In Discover use **Absolute** times so your notes can quote the exact range.

## By host

```
host.name:"<HOSTNAME>"
```

```
host.name:"<HOSTNAME>" and event.category:"process" and event.type:"start"
```

```
host.name:"<HOSTNAME>" and event.category:"network"
```

## By user

```
user.name:"<USERNAME>"
```

```
user.name:"<USERNAME>" and event.code:("4624" or "4625")
```

```
user.name:"<USERNAME>" and event.category:"process" and event.type:"start"
```

## By process

```
process.name:"<PROCESS.EXE>" and host.name:"<HOSTNAME>"
```

```
process.parent.name:"<PARENT.EXE>" and host.name:"<HOSTNAME>"
```

```
process.entity_id:"<ENTITY_ID>" or process.parent.entity_id:"<ENTITY_ID>"
```

```
process.hash.sha256:"<SHA256>"
```

## Scenario helpers

Failed logons and their source:

```
event.code:"4625" and host.name:"<HOSTNAME>"
```

Encoded PowerShell and its parent:

```
process.name:("powershell.exe" or "pwsh.exe") and process.args:("-e" or "-E" or "-enc" or "-Enc" or "-EncodedCommand")
```

Run key changes:

```
event.category:"registry" and registry.path:*\\CurrentVersion\\Run\\*
```

Scheduled task creation:

```
process.name:"schtasks.exe" or event.code:"4698"
```

Account discovery:

```
process.name:("net.exe" or "net1.exe" or "whoami.exe" or "cmdkey.exe") and host.name:"<HOSTNAME>"
```

## Data source filters

| Source | Filter |
|---|---|
| Elastic Defend | `data_stream.dataset:"endpoint.events.process"` (also `.registry`, `.network`, `.file`) |
| Sysmon | `data_stream.dataset:"windows.sysmon_operational"` |
| Windows Security log | `data_stream.dataset:"system.security"` |
| Alerts | Security > Alerts, or index `.alerts-security.alerts-default` |
