# RUN.md

Step-by-step guide to build and run the lab on your own machine. Everything is local and free. Nothing in this repo has been run yet; the results are yours to produce.

Expected cost: **$0**. No cloud account or paid trial is used. Elastic runs as self-managed Basic. Elastic Defend is used for event telemetry, malware prevention and the blocklist only.

## 0. Host requirements

| Need | Amount |
|---|---|
| Free RAM | about 16 GB (Elastic about 7 GB, Windows VM 6 to 8 GB, rest for the host) |
| Free disk | about 60 GB |
| CPU | 4 cores or more with hardware virtualisation enabled in BIOS / UEFI |
| Software | Docker Engine or Docker Desktop, VirtualBox 7, a bash shell (Linux, macOS, WSL or Git Bash) |

Read `elastic/HOST-NOTES.md` for `vm.max_map_count` and memory settings.

## 1. Install VirtualBox

1. Download VirtualBox 7 for your host OS from https://www.virtualbox.org/wiki/Downloads and install it.
2. In VirtualBox: File > Tools > Network Manager > Host-only Networks. Make sure one exists. Note the host address (usually `192.168.56.1`). This is `LAB_HOST_IP`.

On a Windows host with Docker Desktop (WSL 2), VirtualBox 7 runs alongside Hyper-V but VMs can be slower. That is expected.

## 2. Create the Windows 11 evaluation VM and snapshot it

1. Download the Windows 11 Enterprise evaluation ISO (free, 90 days) from https://www.microsoft.com/en-us/evalcenter/evaluate-windows-11-enterprise
2. New VM: type Windows 11 (64-bit), 6 to 8 GB RAM, 2 to 4 CPUs, 64 GB dynamic disk, EFI + Secure Boot + TPM 2.0 (VirtualBox sets these for Windows 11).
3. Network: Adapter 1 = NAT (for downloads during setup). Adapter 2 = Host-only (the network from step 1).
4. Install Windows with a local account. Install VirtualBox Guest Additions.
5. Rename the computer to something you will recognise in Kibana, for example `EAQL-WIN11`, and reboot.
6. Power off and take a snapshot named `base-os`.

## 3. Start Elastic

On the host:

```bash
cd elastic
cp .env.example .env
# edit .env: set every password and key to your own random values,
# and set LAB_HOST_IP / LAB_BIND_IP to the host-only address from step 1
sudo sysctl -w vm.max_map_count=262144     # see HOST-NOTES.md for Docker Desktop
docker compose up -d elasticsearch
docker compose ps                           # wait until elasticsearch is "healthy"
```

Set the `kibana_system` password to the value in `.env`:

```bash
set -a; . ./.env; set +a
docker compose exec -T elasticsearch curl -s -u "elastic:${ELASTIC_PASSWORD}" \
  -H 'Content-Type: application/json' \
  -X POST http://localhost:9200/_security/user/kibana_system/_password \
  -d "{\"password\":\"${KIBANA_SYSTEM_PASSWORD}\"}"
docker compose up -d kibana
docker compose ps                           # wait until kibana is "healthy" (2 to 5 minutes)
```

Create the Fleet Server service token and put it in `.env`:

```bash
docker compose exec -T elasticsearch curl -s -u "elastic:${ELASTIC_PASSWORD}" \
  -X POST http://localhost:9200/_security/service/elastic/fleet-server/credential/token/lab-fleet-server
# copy the "value" field into FLEET_SERVER_SERVICE_TOKEN in .env
docker compose up -d fleet-server
```

Open http://127.0.0.1:5601 and log in as `elastic`. Go to **Fleet > Agents**. The Fleet Server agent on policy `Lab Fleet Server Policy` should become **Healthy** within a few minutes.

Check the licence is Basic: Stack Management > License Management.

## 4. Create the Fleet policy for the Windows endpoint

In Kibana:

1. **Fleet > Agent policies > Create agent policy**. Name `Lab Windows Endpoint`. Keep "Collect system logs and metrics" ticked (adds the System integration, which reads the Windows Security log, including event 4625).
2. Open the policy > **Add integration > Windows**. Keep the Sysmon Operational channel enabled (it is on by default). Save.
3. **Add integration > Elastic Defend**. Environment: Traditional Endpoints. Preset: **Data Collection** (all events, no preventions). Save.
4. Edit the Elastic Defend integration in the policy:
   - Event collection (Windows): make sure Process, Network, File and Registry are on.
   - **Malware protections: on, Prevent**, with user notification on.
   - Leave every other protection setting as it is.
   - Save.
5. Security > Manage > **Blocklist**: optional, add one entry for a harmless test file hash you create yourself, to see how a blocklist entry is shown. Remove it when done.
6. **Fleet > Enrollment tokens**: copy the token for `Lab Windows Endpoint`. Do not paste it into any file in this repo.

## 5. Enrol the Elastic Agent on the VM

1. Start the VM. Copy the `endpoint` folder to `C:\eaql\endpoint` (shared folder or drag and drop).
2. From the VM, check the host is reachable:

   ```powershell
   Test-NetConnection 192.168.56.1 -Port 8220
   Test-NetConnection 192.168.56.1 -Port 9200
   ```

3. Elevated PowerShell:

   ```powershell
   Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force
   cd C:\eaql\endpoint
   .\Install-ElasticAgent.ps1 -FleetUrl https://192.168.56.1:8220 -EnrollmentToken <paste token>
   ```

4. Kibana > Fleet > Agents: the VM shows **Healthy** on `Lab Windows Endpoint`. Security > Manage > Endpoints lists it.

## 6. Install Sysmon

Official page: https://learn.microsoft.com/en-us/sysinternals/downloads/sysmon (the script downloads `https://download.sysinternals.com/files/Sysmon.zip` and checks the Microsoft signature).

```powershell
cd C:\eaql\endpoint
.\Install-Sysmon.ps1
```

In Kibana Discover, check events arrive with `data_stream.dataset:"windows.sysmon_operational"`.

Then install Atomic Red Team (still elevated, NAT still connected):

```powershell
.\Install-AtomicRedTeam.ps1
Invoke-AtomicTest T1059.001 -TestNumbers 15 -GetPrereqs
```

Prepare scenario 01 (creates `labuser`, enables failed logon auditing): follow "Prepare" in `scenarios/01-T1110.001-failed-logons.md`.

Now:

1. Disable the NAT adapter (VirtualBox: Devices > Network > uncheck "Connect Network Adapter" for Adapter 1). Only host-only remains.
2. Take a snapshot named `clean-before-scenarios`.

## 7. Import the detection rules

On the host:

```bash
cd ..   # repo root
curl -s -u "elastic:${ELASTIC_PASSWORD}" -H 'kbn-xsrf: true' \
  -F file=@detections/lab-rules.ndjson \
  http://127.0.0.1:5601/api/detection_engine/rules/_import
```

Or Kibana > Security > Rules > Detection rules (SIEM) > Import rules.

The five `LAB ...` rules import disabled. Select them > Bulk actions > **Enable**. Also make sure the prebuilt **Endpoint Security (Elastic Defend)** rule is enabled so Elastic Defend malware alerts reach the Alerts page.

## 8. Run each scenario

For each file in `scenarios/` in order (01 to 05), in an elevated PowerShell on the VM:

```powershell
Invoke-AtomicTest <technique> -TestNumbers <n> -ShowDetailsBrief
Invoke-AtomicTest <technique> -TestNumbers <n> -CheckPrereqs
Invoke-AtomicTest <technique> -TestNumbers <n>           # plus -InputArgs where the file says so
```

Write down the exact time you started each test. Wait at least 5 minutes before moving on so the rule has a run window. Run the scenario cleanup before the next one.

| # | Command |
|---|---|
| 01 | `Invoke-AtomicTest T1110.001 -TestNumbers 1 -InputArgs @{user="labuser"}` |
| 02 | `Invoke-AtomicTest T1059.001 -TestNumbers 15` |
| 03 | `Invoke-AtomicTest T1547.001 -TestNumbers 1` |
| 04 | `Invoke-AtomicTest T1053.005 -TestNumbers 2 -InputArgs @{time="23:59"}` |
| 05 | `Invoke-AtomicTest T1087.001 -TestNumbers 8` |

## 9. Find the alert in Kibana

1. Security > **Alerts**. Filter `kibana.alert.rule.name : "LAB*"` or by host.
2. Open the alert > **Analyze event** for the process tree, and **Investigate in timeline**.
3. Use `detections/kql-triage-queries.md` in Discover (KQL, not Kusto) for the host, user, process and time window.
4. Work the matching playbook in `playbooks/`.
5. Set the alert status (Acknowledged, then Closed) in Kibana when the ticket is done.

## 10. Open a ServiceNow ticket from the template

**PDI signup:** go to https://developer.servicenow.com, create a free account, and request a Personal Developer Instance. Requests can be waitlisted. The instance hibernates when idle (wake it from the developer portal) and can be reclaimed after 10 days without a PDI login, so log in every few days while you work on the lab.

For each alert:

1. Incident > Create New. Short description from `servicenow/short-description-pattern.md`.
2. Category, subcategory, impact and urgency from `servicenow/classification-priority.md` (add the Security category once, as described in `servicenow/README.md`).
3. Fields from `servicenow/security-ticket-fields.csv`.
4. Work notes from `servicenow/work-note-template.md`.
5. Either close with `servicenow/resolution-note-template.md`, or reassign to `SOC L2` with the escalation reason.
6. Optional: create SLA definitions from `servicenow/sla-sample.md` (sample values).

**No PDI?** Use `servicenow/markdown-ticket-log.md` instead, in a local copy outside this repo or in the gitignored `local/` folder. In that case leave ServiceNow off your resume.

Phishing: open each `.eml` in `phishing/samples/` in a text editor, work through `phishing/checklist.md`, and log one ticket per sample using `playbooks/phishing-report.md`.

## 11. Write your own triage notes and a handoff note

- One case note per alert from `handoff/case-note-template.md`.
- One shift handoff from `handoff/shift-handoff-template.md` covering everything you opened, closed and escalated.
- Keep your notes in `local/` (gitignored) or your own private space. Only publish them after you remove hostnames, usernames and anything personal you do not want public.

## 12. Cleanup

On the VM:

```powershell
Invoke-AtomicTest T1547.001 -TestNumbers 1 -Cleanup
Invoke-AtomicTest T1053.005 -TestNumbers 2 -Cleanup
Remove-Item "$env:TEMP\passwords.txt" -ErrorAction SilentlyContinue
Remove-LocalUser -Name labuser
```

Or restore the `clean-before-scenarios` snapshot. To remove the tools: `.\Install-ElasticAgent.ps1 -Uninstall` and `.\Install-Sysmon.ps1 -Uninstall`.

## 13. Shut down

```bash
cd elastic
docker compose stop          # keeps data for next time
# or
docker compose down -v       # removes containers and all lab data
```

Power off the VM. The evaluation licence lasts 90 days; restore `base-os` or rebuild after that.

## Troubleshooting

**Elasticsearch memory**
- `max virtual memory areas vm.max_map_count [65530] is too low`: run the sysctl command in `elastic/HOST-NOTES.md`.
- Container exits with code 137 or keeps restarting: out of memory. Raise Docker Desktop memory, raise `ES_MEM_LIMIT`, or lower `ES_HEAP` to `1g`.
- `memory locking requested ... but memory is not locked`: remove `bootstrap.memory_lock=true` from the compose file on hosts that do not allow memlock.

**Agent not enrolling**
- `Test-NetConnection` to 8220 and 9200 fails: check `LAB_BIND_IP` in `.env`, the host firewall (allow inbound 8220 and 9200 on the host-only adapter only), and that the VM's host-only adapter has a 192.168.56.x address.
- Certificate errors: the lab Fleet Server uses a self-signed certificate, so `--insecure` is required. Use it only on the host-only network.
- Agent enrols but stays Unhealthy or no data: Fleet > Settings > Outputs must show `http://<LAB_HOST_IP>:9200` as default. Check `C:\Program Files\Elastic\Agent\elastic-agent.exe status` on the VM.
- Wrong policy: the enrollment token must belong to `Lab Windows Endpoint`.

**Rule not firing**
- Rule enabled after the test ran: rules only look back 6 minutes. Run the scenario again.
- No source events: search the rule's index pattern in Discover for the time of the test. If nothing is there, fix collection first (integration missing, Sysmon not running, 4625 auditing off).
- Values do not match: `process.args` and `process.name` are case-sensitive keyword fields. Compare the exact value in Discover and adjust the query.
- Open the rule > **Execution results** for errors such as missing indices.
- Threshold rule: needs 5 failures for the same `host.name` and `user.name` inside one window.

**Windows Defender or Elastic Defend blocks a test**
- Confirm the VM is isolated (NAT disconnected, host-only only) and that you are on the `clean-before-scenarios` snapshot.
- Look at the block in Windows Security > Protection history or in Kibana Alerts. A blocked test is still a result: record it.
- If you want the test to complete, add a narrow exclusion for `C:\AtomicRedTeam` in the VM only, run the test, then remove the exclusion. Do not turn off protection on your host or any other machine.
- When finished, restore the snapshot.

## What to record yourself, and what you may then say

Record, from your own run:

- The date you ran each scenario and the exact command used.
- For each scenario: whether the expected telemetry appeared, whether the alert fired, and what you changed if it did not.
- Your own screenshots of alerts, the process tree and tickets, kept privately or in `local/`.
- Your ServiceNow ticket numbers (or local Markdown log IDs), work notes and resolution notes.
- Your phishing verdicts for the three samples.
- Your shift handoff note.

Until you have done this, describe the project as built and written (files, rules, playbooks, templates). After you have run every step above and have your own records, you may say you deployed the lab, ran the five scenarios, triaged the alerts in Kibana, logged them as tickets (ServiceNow only if you used a PDI), worked the phishing samples and wrote shift-handoff notes. Only claim what you actually did.
