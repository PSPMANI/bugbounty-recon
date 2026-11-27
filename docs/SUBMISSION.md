# Submission — end to end

From a confirmed finding to a resolved, paid report. The toolkit takes you
through step 3; steps 4–7 are actions you perform in your own platform account.

## 1. Verify (do not skip)
Reproduce the finding manually. If you cannot reproduce it by hand, it is not a
report. Capture evidence as you go: the exact request, the response, a
screenshot or short clip if the impact is visual.

## 2. Generate the draft
```bash
python gen-report.py output/<run-folder>/nuclei-findings.json
```
Open `output/<run-folder>/reports/index.md`, pick the confirmed findings, and
edit each draft report:
- Replace the placeholder reproduction steps with your **real** steps.
- Write a **specific** impact statement tied to this application.
- Re-rate severity honestly (use a CVSS calculator; attach the vector).
- Delete the "DRAFT" warning footer once you have verified it.

For a finding you found entirely by hand (not from nuclei), start from
[`../templates/report-template.md`](../templates/report-template.md) instead.

## 3. Pre-submission checklist
- [ ] Reproduced manually, not just a scanner hit
- [ ] Asset is explicitly in the program's in-scope list
- [ ] Vulnerability class is **not** on the program's exclusions list
- [ ] Searched the program's disclosed/hacktivity reports for duplicates
- [ ] Impact is concrete and specific to this target
- [ ] No destructive or out-of-scope testing was performed
- [ ] Evidence attached (request/response, screenshots)
- [ ] One vulnerability per report (do not bundle unrelated issues)

## 4. Submit (your account, your click)
Log in to the program's platform (HackerOne / Bugcrowd / Intigriti / YesWeHack
/ Immunefi), open the program, and use **Submit report**. Paste the finished
report, set the severity, attach evidence. The toolkit does not submit for you:
submission requires your account, and platforms penalize automated or
unverified submissions.

> Tip: platforms strongly favor one well-written, verified report over ten
> auto-generated ones. Quality is your reputation score.

## 5. Respond to triage
A triager will ask questions or request more proof. Reply quickly and
precisely. Do not re-test in ways that exceed scope to "prove it harder."

## 6. Track state
Each report moves: New → Triaged → Resolved → Bounty (or Duplicate /
Informational / N-A). Keep your own log so you learn which recon signals convert.

## 7. Disclosure
Only disclose publicly if and when the program allows it, after it is fixed, and
usually with their coordination. Never disclose a live, unfixed vulnerability.

---

## What "end to end" means here
This toolkit automates **discovery → candidate findings → report drafts**. The
final **verify-and-submit** is deliberately manual: it is where legal
responsibility, account ownership, and report quality all live. Automating it
would get your program access revoked and earn you nothing.
