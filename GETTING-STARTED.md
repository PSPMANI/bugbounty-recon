# Getting started with bug bounty

An honest, start-to-finish roadmap for a beginner. Bug bounty is a **skill you
build**, not a tool you run — this toolkit is one small piece of it. Read this
before you point the scanner at anything.

## Mindset first (so you don't quit)

- Your **first valid payout can take weeks or months.** That is normal for
  everyone. Most people quit at this stage.
- The money is in **manual skill**, not automated scanners. The scanner maps the
  attack surface; your brain finds the bug.
- You win by going **deep in one vulnerability type**, not shallow in all of them.
- You only ever test what a program **authorizes**, and only on **your own test
  accounts**. Accessing anyone else's account or data is a crime, not research.

## The 4 phases

### Phase 1 - Learn how web apps break (2-6 weeks, free)
You cannot find bugs you do not understand. Before scanning anything:

- **PortSwigger Web Security Academy** - https://portswigger.net/web-security
  Free, and the single best resource that exists. Do the labs on SQL injection,
  XSS, access control (IDOR), authentication, and SSRF.
- **OWASP Top 10** - https://owasp.org/www-project-top-ten/
  The ten most common bug classes. Learn what each one actually is.
- **Burp Suite Community Edition** (free) - https://portswigger.net/burp
  The intercepting proxy every hunter uses to see and modify HTTP requests.

### Phase 2 - Learn to read real bugs (ongoing)
- **HackerOne Hacktivity** - https://hackerone.com/hacktivity
  Publicly disclosed reports. Reading how real hunters found real bugs teaches
  you more than any course.
- Pick **one bug class** and go deep. **Access control / IDOR** is the most
  beginner-friendly and still pays well.

### Phase 3 - Practice on authorized targets
1. Make a free account on **HackerOne** (https://hackerone.com) or
   **Bugcrowd** (https://bugcrowd.com).
2. Start with a **VDP (Vulnerability Disclosure Program)** - no money, but real,
   authorized, low-competition practice. Bounty programs are hammered by
   thousands of pros; a beginner with a scanner finds nothing there.
3. **Read the program policy** before touching anything:
   - Copy the **in-scope root domains** into `scope.txt`.
   - Find the **automated testing** rule. Many programs ban scanners like the
     ones in this toolkit - if so, do not run it against them.
4. Per-target workflow:
   1. **Recon** - map the surface (this toolkit: subdomains -> live hosts ->
      endpoints -> nuclei scan). See [docs/WORKFLOW.md](docs/WORKFLOW.md).
   2. **Test manually** - take endpoints from recon and probe them in Burp for
      your chosen bug class. This is where bugs are actually found.
   3. **Verify** - confirm it is real, only on accounts you own.
   4. **Report** - write it up. See [docs/SUBMISSION.md](docs/SUBMISSION.md).
   5. **Repeat.**

### Phase 4 - Scale up (months in)
- Move from VDPs to paid programs once you can find bugs by hand.
- Build reputation; invitations to private, less-crowded programs follow.

## Where you are now

- [x] Toolkit installed (recon + scan)
- [ ] Learn the fundamentals (Phase 1 - **start here, today**)
- [ ] HackerOne/Bugcrowd account + first VDP
- [ ] First manual finding, verified
- [ ] First report submitted

## The single most important thing

**Do not start by scanning.** Start by doing **10-15 PortSwigger labs** so you
recognize a bug when your scanner - or your own eyes - find one. A scanner
result means nothing if you cannot tell whether it is real or explain its
impact. That judgment is the skill that earns money.

## The legal line (never cross it)

- Test only assets a program lists as **in scope**, under its rules.
- Test account-level issues only with **your own test accounts**.
- Never access, view, or modify another person's account or data.
- A bug bounty program's scope is permission to test *that application* - it is
  never permission to break into real users' accounts.

See [docs/AUTHORIZATION.md](docs/AUTHORIZATION.md) for the full legal checklist.
