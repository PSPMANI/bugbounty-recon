# Workflow — how the pipeline thinks

The goal of recon is to turn a program's scope into a short list of **verified,
high-impact, in-scope** issues worth reporting. Automation does the breadth;
you do the depth.

## The stages

### 1. Passive subdomain enumeration (`subfinder`)
Pulls known subdomains from public sources (certificate transparency, passive
DNS, search engines). No packets hit the target yet. Output: `subs-raw.txt`.

### 2. Scope guard
The critical filter. Every host that does not end in one of your authorized
root domains is dropped here, **before any active traffic**. Output:
`subs-inscope.txt`. Check the dropped count in the summary — a large drop is
normal and healthy.

### 3. Resolution (`dnsx`)
Resolves the in-scope hosts to confirm which actually exist in DNS. Output:
`resolved.txt`.

### 4. Probing + crawling (`httpx`, `katana`)
`httpx` finds live web services and fingerprints them (status, title, tech).
`katana` crawls those live hosts to depth 2, surfacing endpoints and parameters
that are the real attack surface. Outputs: `httpx.txt`, `live-urls.txt`,
`endpoints.txt`.

### 5. Scanning (`nuclei`)
Runs the community template library against confirmed-live, in-scope hosts:
known CVEs, exposed panels/config, default credentials, misconfigurations,
takeover candidates. Outputs: `nuclei-findings.txt`, `nuclei-findings.json`.

## Then the human part (this is where bounties are actually won)

Scanners find *candidates*, not *bugs*. For each finding:

1. **Reproduce it manually** in a browser or with curl/Burp. Scanner false
   positives are common; a report based on an unverified hit gets you penalized.
2. **Judge real impact** for this specific target. A "finding" with no security
   consequence is informational and pays nothing.
3. **Check for duplicates** against the program's disclosed reports.
4. **Re-rate severity** — the template's default severity is a guess.

Then run the report generator on the findings you confirmed:

```bash
python gen-report.py output/<run-folder>/nuclei-findings.json
```

It writes draft reports to `output/<run-folder>/reports/`. Edit each draft
(fill in the real reproduction steps and impact), then follow
[`SUBMISSION.md`](SUBMISSION.md).

## Where the manual work goes beyond nuclei

nuclei is pattern-matching. The high-value bugs (IDOR, broken access control,
business-logic flaws, auth bypass) are found by hand using the `endpoints.txt`
and `live-urls.txt` this pipeline hands you, plus a proxy like Burp Suite. Use
the automation to map the surface fast, then dig manually.
