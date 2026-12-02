# Short description pattern

```
[SEC][<SEVERITY>] <ATT&CK ID> <what happened> on <host> (<user>)
```

| Part | Values |
|---|---|
| `<SEVERITY>` | LOW, MED, HIGH, CRIT (from the playbook severity guide) |
| `<ATT&CK ID>` | Technique or sub-technique ID from the rule, for example T1059.001 |
| `<what happened>` | Plain words, 3 to 8 words, no jargon |
| `<host>` | `host.name` from the alert |
| `<user>` | `user.name` from the alert, or `n/a` |

Pattern examples with placeholders only:

```
[SEC][<SEV>] T1110.001 Repeated failed logons for <user> on <host> (<user>)
[SEC][<SEV>] T1059.001 Encoded PowerShell started on <host> (<user>)
[SEC][<SEV>] T1547.001 New Run key value on <host> (<user>)
[SEC][<SEV>] T1053.005 Scheduled task created on <host> (<user>)
[SEC][<SEV>] T1087.001 Local account discovery on <host> (<user>)
[SEC][<SEV>] Phishing report from <reporter> - <subject keyword>
```

Keep it under 100 characters. No passwords, tokens, full URLs or personal data in the short description.
