# Playbook: user-reported phishing

Applies to: emails reported by users. Use with `phishing/checklist.md`.

## Triage questions

1. Who reported it, when, and did they click a link, open an attachment, or reply?
2. Who is the real sender (`From`, `Return-Path`, `Reply-To`) and do they match?
3. Do SPF, DKIM and DMARC pass for the `From` domain (`Authentication-Results` header)?
4. Where do the links really go (hover text vs `href`), and are the domains look-alikes or newly seen?
5. What attachments are there, what type are they really, and what is their hash?
6. How many other users got the same email (same subject, sender or link)?

## Evidence to capture

- Original email as `.eml` (not a forward), stored in the case folder.
- Header summary: From, Return-Path, Reply-To, Subject, Date, Message-ID, first external `Received` hop, SPF / DKIM / DMARC results.
- All URLs defanged (`hxxps://example[.]net/...`) and attachment names with SHA-256.
- Results from free URL / file reputation lookups (record the tool and time; never upload internal or personal documents).
- User actions and any endpoint alerts on the reporter's host after the email arrived.

## Severity guide

| Condition | Severity |
|---|---|
| Spam or marketing, no malicious link or attachment | Low |
| Credential-harvest link or suspicious attachment, user did not interact | Medium |
| User clicked the link or opened the attachment, or entered credentials | High |
| Credentials entered and later sign-in from an unknown location, or malware alert on the host | Critical, escalate immediately |

## Close as false positive when

- The email is legitimate: authentication passes for the real sender domain, links go to that domain, and the business owner confirms it.
- The email is a known internal awareness test.

Close as "spam, no action" when it is unwanted but not malicious.

## Escalate to L2 when

- The user clicked, opened, or entered credentials.
- The email reached several users or executives.
- The attachment is an executable, script, macro document, or password-protected archive.
- Authentication fails and the sender imitates an internal or partner domain.

Tell the user what to do next (do not click, delete after the case is opened, change password if credentials were entered) using the team's standard wording.
