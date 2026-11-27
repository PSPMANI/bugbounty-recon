# [Vulnerability title — concise, specific, e.g. "Stored XSS in profile bio field"]

| Field | Value |
|-------|-------|
| **Severity** | Critical / High / Medium / Low |
| **CVSS** | 0.0 (vector string) |
| **Asset / URL** | https://app.example.com/path |
| **Program** | [program name + platform] |
| **Date** | YYYY-MM-DD |

## Summary
One or two sentences: what the vulnerability is and where it lives.

## Steps to reproduce
1. Precise, numbered, copy-pasteable steps.
2. Include the exact request/payload.
3. Anyone on the triage team must be able to follow these and see the same result.

## Proof of concept
```http
POST /api/endpoint HTTP/1.1
Host: app.example.com
...

payload
```
_Screenshots or a short video clip go here if the result is visual._

## Impact
The concrete, business-relevant consequence. What can an attacker actually do,
to whom, and why does it matter for THIS application? This section decides your
payout — be specific, not generic.

## Affected component / scope
Confirm the asset is in the program's in-scope list. Quote the scope line.

## Remediation
A concrete, actionable fix (not just "sanitize input" — say how).

## References
- CWE-XXX
- OWASP / CVE / vendor advisory links

---
Checklist before submitting:
- [ ] Reproduced manually (not just a scanner hit)
- [ ] Confirmed in-scope
- [ ] Searched the program's disclosed reports for duplicates
- [ ] Impact is specific to this target
- [ ] No destructive testing performed
