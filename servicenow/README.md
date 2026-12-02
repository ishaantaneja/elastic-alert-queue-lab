# ServiceNow templates

Templates for logging lab alerts as Security Incidents or Incidents in a ServiceNow Personal Developer Instance (PDI). All files are blank templates. No tickets are filled in.

| File | Use |
|---|---|
| `short-description-pattern.md` | One-line title format |
| `classification-priority.md` | Category, subcategory and priority from impact and urgency |
| `work-note-template.md` | Triage updates while the ticket is open |
| `resolution-note-template.md` | Closing a ticket |
| `sla-sample.md` | **Sample** response and resolution targets for practice |
| `security-ticket-fields.csv` | Field definitions for a security ticket, values blank |
| `markdown-ticket-log.md` | Fallback log if no PDI is available |

## Which table

The lab uses the standard **Incident** table that every PDI has. As the PDI admin, add a `Security` choice to the Incident Category field (System Definition > Choice Lists, table `incident`, element `category`) and the subcategories in `classification-priority.md`. The extra security fields in `security-ticket-fields.csv` go into the description and work notes.

## PDI notes

- Sign up at developer.servicenow.com, then request an instance. Requests can be waitlisted.
- The instance hibernates when idle. Wake it from the developer portal.
- An instance can be reclaimed after 10 days without a PDI login. Log in to the instance itself at least every few days while you use it.
- If you cannot get a PDI, use `markdown-ticket-log.md` instead and do not list ServiceNow on your resume.
