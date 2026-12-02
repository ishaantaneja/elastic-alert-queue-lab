# Host notes: sysctl and memory

## vm.max_map_count

Elasticsearch needs `vm.max_map_count` of at least 262144 on the Docker host.

Linux host:

```bash
sudo sysctl -w vm.max_map_count=262144
echo 'vm.max_map_count=262144' | sudo tee /etc/sysctl.d/99-elasticsearch.conf
```

Docker Desktop on Windows (WSL 2 backend), run in PowerShell after Docker Desktop starts:

```powershell
wsl -d docker-desktop -u root sysctl -w vm.max_map_count=262144
```

This resets when Docker Desktop restarts. Run it again before `docker compose up`.

Docker Desktop on macOS sets a value that is already high enough.

## Memory budget

About 16 GB of free RAM on the host covers the whole lab:

| Component | Setting | Default in this repo |
|---|---|---|
| Elasticsearch JVM heap | `ES_HEAP` | 2g |
| Elasticsearch container limit | `ES_MEM_LIMIT` | 4g |
| Kibana container limit | `KIBANA_MEM_LIMIT` | 2g |
| Fleet Server container limit | `FLEET_MEM_LIMIT` | 1g |
| Windows 11 VM | VirtualBox setting | 6 to 8 GB |
| Host OS and Docker | n/a | 2 GB or more |

Rules of thumb:

- Keep `ES_HEAP` at or below half of `ES_MEM_LIMIT`. The rest is used by the filesystem cache.
- Keep `-Xms` and `-Xmx` equal (the compose file does this from one variable).
- On Docker Desktop, raise the WSL 2 or VM memory limit to at least 8 GB so the three containers fit.
- If Elasticsearch exits with code 137, the container ran out of memory. Raise `ES_MEM_LIMIT` or lower `ES_HEAP`.

## Disk

Plan for about 60 GB free: roughly 25 to 30 GB for the Windows VM disk and snapshot, 5 to 10 GB for images and indices, and headroom. Elasticsearch stops writing when its disk passes the flood-stage watermark (95 percent by default).

## Network exposure

`LAB_BIND_IP` publishes ports 9200 and 8220 on the VirtualBox host-only address only. Do not set it to `0.0.0.0` on a shared network. Kibana (5601) is bound to `127.0.0.1` and is only reachable from the host.
