# Playbook: brute force / repeated failed logons

Applies to: `LAB T1110.001 Repeated failed logons for one user on one host` and any alert built on Windows event 4625.

## Triage questions

1. Which account is targeted (`user.name`), and is it a real, enabled account on this host?
2. How many failures, over what time window, and from which source (`source.ip`, `winlog.logon.type`)?
3. Is the source internal, the host itself, or unknown?
4. Did any failure get followed by a success (event 4624) for the same account from the same source?
5. Is the account locked out now (event 4740)?
6. Is this one account (guessing) or many accounts from one source (spraying)?
7. Is there a known reason: password change today, expired service credential, mapped drive?

## Evidence to capture

- Alert ID, rule name, `@timestamp` of first and last failure.
- `host.name`, `user.name`, `source.ip`, logon type, failure reason (`winlog.event_data.SubStatus`).
- Count of 4625 events in the window (KQL: `event.code:"4625" and user.name:"<USER>"`).
- Any 4624 for the same user after the failures.
- Process that made the attempts, if local (`net.exe`, `cmd.exe`, parent chain).

## Severity guide

| Condition | Severity |
|---|---|
| Failures only, single account, source is the host or a known internal device, no success | Low |
| Failures from an unknown internal source, or 20+ failures, or account locked out | Medium |
| Failures followed by a success from the same source, or privileged account targeted | High |
| Success followed by new processes, new accounts or persistence on the host | Critical, escalate immediately |

## Close as false positive when

- The user confirms mistyping and the failures stop, with no success from an unexpected source.
- A service or mapped drive with an old password is identified and the owner fixes it.
- The activity matches a documented test (for this lab: the scenario 01 run, logged with its time).

## Escalate to L2 when

- Any success follows the failures from the same unknown source.
- A privileged or service account is the target.
- Many accounts are targeted from one source (password spraying).
- The source cannot be identified within 15 minutes.
- Follow-on activity (new process, persistence, discovery) is seen on the host.

Escalation note must include: alert ID, account, source, counts, time window, what you checked, and why you are escalating.
