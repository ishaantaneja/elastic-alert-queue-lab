# Phishing triage checklist

Manual checklist for a user-reported email. Work from the original `.eml`, never a forward. Practise on the three synthetic samples in `samples/` (all fake, reserved example domains, defanged links).

## 1. Intake

- [ ] Reporter name, time reported, how it was reported
- [ ] Did the user click, open, reply, or enter credentials?
- [ ] Original `.eml` saved to the case folder

## 2. Sender

- [ ] `From` display name vs actual address
- [ ] `From` domain vs `Return-Path` domain vs `Reply-To` domain
- [ ] Look-alike spelling (swapped letters, extra words, different TLD)
- [ ] First external `Received` hop: sending IP and host
- [ ] Is this sender normal for the recipient?

## 3. Headers: SPF, DKIM, DMARC

Read the `Authentication-Results` header added by the receiving server.

| Check | What it tells you | Pass looks like | Red flag |
|---|---|---|---|
| SPF | Was the sending IP allowed to send for the `Return-Path` (envelope) domain? | `spf=pass` | `spf=fail` or `softfail`, or the SPF domain differs from `From` |
| DKIM | Was the message signed by the domain in `d=` and unchanged in transit? | `dkim=pass header.d=<from domain>` | `dkim=none` or `fail`, or `header.d` is an unrelated domain |
| DMARC | Do SPF or DKIM pass **and** align with the visible `From` domain? | `dmarc=pass` | `dmarc=fail`, or no DMARC record for a domain that should have one |

- [ ] SPF result and domain recorded
- [ ] DKIM result and `d=` domain recorded
- [ ] DMARC result and policy (`p=none / quarantine / reject`) recorded
- [ ] `Message-ID` domain consistent with sender

## 4. Links

- [ ] List every URL from the HTML source, not the display text
- [ ] Display text vs real `href` match?
- [ ] Domain age and reputation from a free lookup (record tool and time)
- [ ] Shorteners, redirects, IP-address URLs, login pages on unrelated domains
- [ ] Defang every URL in notes: `hxxps://example[.]net/path`

## 5. Attachments

- [ ] File name, declared type, real type (double extensions, `.html`, `.iso`, `.lnk`, `.js`, macro documents, password-protected archives)
- [ ] SHA-256 hash
- [ ] Hash reputation from a free lookup (do not upload files that may contain internal or personal data)
- [ ] Never open the attachment on your own machine

## 6. Content

- [ ] Urgency, threats, payment or credential requests
- [ ] Generic greeting, mismatched signature, odd tone
- [ ] Requests to bypass normal process

## 7. Scope and response

- [ ] Search for the same sender, subject or URL across other mailboxes (if your mail platform allows)
- [ ] Check the reporter's host in Kibana for process or network activity after the email arrived
- [ ] Verdict: malicious / suspicious / spam / legitimate
- [ ] Ticket updated (work note), user told the outcome, escalate per `playbooks/phishing-report.md`
