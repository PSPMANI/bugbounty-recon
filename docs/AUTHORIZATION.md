# Authorization — read before you scan anything

Running these tools against a system you are not authorized to test is a crime
in most jurisdictions, regardless of intent or whether a bounty exists:

- **United States** — Computer Fraud and Abuse Act (CFAA)
- **India** — Information Technology Act, 2000, sections 43 & 66
- **UK** — Computer Misuse Act 1990
- **EU** — national laws implementing the Directive on attacks against info systems

A bug-bounty program's policy page **is** your authorization — but only for the
exact assets it lists as in scope, under the rules it states.

## Before every engagement

1. **Find a program with a public policy.** HackerOne, Bugcrowd, Intigriti,
   YesWeHack, Immunefi, or a vendor's own `/security` or `security.txt` page.
2. **Read the scope section.** Copy the in-scope root domains into `scope.txt`.
   List nothing the program does not explicitly name.
3. **Read the rules.** Note:
   - Rate limits / prohibited automated scanning (some programs ban nuclei-style
     mass scanning — respect it or you will be banned).
   - Out-of-scope vuln classes (often: self-XSS, missing headers, rate limiting,
     clickjacking on non-sensitive pages, best-practice "findings").
   - Required test markers (some want a custom `X-Bug-Bounty: <username>` header
     on all traffic — add it to httpx/nuclei if so).
   - Whether automated tooling is allowed at all.
4. **No destructive testing.** No DoS, no data exfiltration beyond proof, no
   pivoting, no accessing other users' data beyond the minimum to prove impact.
5. **Stay in your lane.** If recon surfaces a clearly sensitive system, stop and
   check scope before touching it.

## What this toolkit does to help

- The **scope guard** drops any discovered host that is not under a root domain
  in `scope.txt`, so passive enumeration can never spill active traffic onto
  out-of-scope infrastructure.
- `config/nuclei-config.yaml` excludes `dos`, `fuzz`, and `intrusive` template
  tags by default and rate-limits requests.

Neither replaces your responsibility to read and follow each program's policy.

## If you are unsure whether something is in scope

It is out of scope. Ask the program, or leave it alone.
