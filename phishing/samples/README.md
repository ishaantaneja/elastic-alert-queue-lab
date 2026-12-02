# Synthetic phishing samples

**All three files are fake.** They were written for practice in this lab. Every domain is a reserved documentation domain (example.com, example.net), every IP is from the RFC 5737 documentation ranges, every link is defanged (`hxxps`, `[.]`), and no real company, brand or person is named. Each file carries an `X-Lab-Sample` header and a `[LAB SAMPLE]` subject prefix.

| File | Theme | What to find |
|---|---|---|
| `sample-01-password-expiry.eml` | Fake IT password-expiry notice | Display name vs address, SPF fail, DMARC fail, link to look-alike host |
| `sample-02-invoice-attachment.eml` | Fake supplier invoice with attachment | Reply-To mismatch, DKIM signed by another domain, double-extension style attachment name |
| `sample-03-shared-document.eml` | Fake shared-document notification | Display text vs real link mismatch, newly seen domain, passes SPF but DMARC alignment fails |

The attachment in sample 02 is a short plain-text file that says it is a lab sample.

Open them in a text editor, not a mail client.
