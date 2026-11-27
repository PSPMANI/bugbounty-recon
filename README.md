# recon-toolkit

A reusable reconnaissance and vulnerability-scanning pipeline for **authorized** bug-bounty and penetration-testing work. It chains the [ProjectDiscovery](https://github.com/projectdiscovery) stack into one command, with a built-in **scope guard** that refuses to touch any host outside the scope file you define.

> ⚠️ **Authorized testing only.** Scanning systems you do not own or do not have explicit written permission to test is illegal in most jurisdictions (e.g. the US CFAA, India's IT Act s.43/66). A public bug-bounty program's policy page *is* that permission — but only for the assets it lists as in-scope. Read [`docs/AUTHORIZATION.md`](docs/AUTHORIZATION.md) before your first run.

> 🧭 **New to bug bounty?** Start with [`GETTING-STARTED.md`](GETTING-STARTED.md) — an honest, phase-by-phase roadmap from zero to your first submitted report.

## What it does

```
scope.txt ─► subfinder ─► [scope guard] ─► dnsx ─► httpx ─► katana ─► nuclei ─► output/
            (passive subs)  (drop OOS)    (resolve) (probe)  (crawl)  (scan)    │
                                                                                 ▼
                                               gen-report.py ─► reports/  (submission-ready drafts)
```

1. **subfinder** — passive subdomain enumeration (no packets to the target).
2. **scope guard** — drops every discovered host that is not under a root domain in your scope file.
3. **dnsx** — resolves the survivors to live DNS records.
4. **httpx** — probes for live HTTP/S services, titles, tech, status codes.
5. **katana** — crawls the live hosts for endpoints and parameters.
6. **nuclei** — runs the community template library (CVEs, misconfigs, exposures, default creds) against the confirmed-live, in-scope hosts.

Every stage writes to a timestamped folder under `output/`, so each engagement is self-contained and auditable.

## Quick start

```bash
# 1. install the tools (needs Go 1.21+)
./install.sh            # Linux / macOS
./install.ps1           # Windows (PowerShell)

# 2. define your authorized scope
cp scope.example.txt scope.txt
$EDITOR scope.txt       # one root domain per line

# 3. run the recon + scan
./recon.sh scope.txt            # Linux / macOS
./recon.ps1 -ScopeFile scope.txt  # Windows

# 4. turn findings into submission-ready report drafts
python gen-report.py output/<run-folder>/nuclei-findings.json
```

## From findings to a paid report

The pipeline finds **candidates**; you confirm **bugs**. After a run:

1. `gen-report.py` converts nuclei findings into one Markdown draft per issue
   under `output/<run>/reports/`, sorted by severity, plus an `index.md`.
2. You **manually verify** each finding, fill in real reproduction steps and
   impact, and re-rate severity.
3. You submit the verified ones through your own platform account.

The toolkit automates discovery → drafts. The final verify-and-submit is
deliberately manual — see [`docs/SUBMISSION.md`](docs/SUBMISSION.md) for the
full end-to-end process and why. For hand-found bugs, start from
[`templates/report-template.md`](templates/report-template.md).

## Why the scope guard matters

Passive enumeration tools return *related* hosts, not just in-scope ones — acquisitions, shared infra, third-party SaaS. Scanning those is the single most common way researchers get banned from a program or land in legal trouble. This toolkit treats the scope file as a hard allowlist: a host that does not end in one of your listed root domains never reaches the active stages (httpx/katana/nuclei). See [`docs/WORKFLOW.md`](docs/WORKFLOW.md).

## Layout

| Path | Purpose |
|------|---------|
| `install.sh` / `install.ps1` | Install the Go-based tools |
| `recon.sh` / `recon.ps1` | The main pipeline |
| `gen-report.py` | Turn nuclei findings into submission-ready report drafts |
| `scope.example.txt` | Template scope file (copy to `scope.txt`) |
| `config/nuclei-config.yaml` | Rate limits + severity defaults for nuclei |
| `templates/report-template.md` | Manual report template for hand-found bugs |
| `GETTING-STARTED.md` | Beginner roadmap: zero → first report |
| `docs/WORKFLOW.md` | The methodology, stage by stage |
| `docs/SUBMISSION.md` | End-to-end: finding → report → submission |
| `docs/AUTHORIZATION.md` | Legal checklist — read before scanning |
| `output/` | Per-run results (git-ignored) |

## License

MIT — see [`LICENSE`](LICENSE).
