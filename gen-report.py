#!/usr/bin/env python3
"""
gen-report.py — turn nuclei JSON findings into submission-ready reports.

Reads a nuclei JSON export (the -je file produced by recon.sh/recon.ps1) and
writes one clean Markdown report per finding into <run>/reports/, plus an
index.md summary. These are DRAFTS: you must manually verify each one before
submitting. Nothing is sent anywhere.

Usage:
    python gen-report.py output/20260101-120000/nuclei-findings.json
    python gen-report.py <run-folder>            # finds the json inside it

Run with -I for isolation when pointing at untrusted output:
    python -I gen-report.py <path>
"""
import json
import os
import re
import sys
from datetime import date

SEV_ORDER = {"critical": 0, "high": 1, "medium": 2, "low": 3, "info": 4, "unknown": 5}


def slugify(s: str) -> str:
    s = re.sub(r"[^a-zA-Z0-9]+", "-", s or "finding").strip("-").lower()
    return s[:60] or "finding"


def load_findings(path: str):
    with open(path, "r", encoding="utf-8", errors="replace") as f:
        text = f.read().strip()
    if not text:
        return []
    # nuclei -je writes a JSON array; -jsonl writes one object per line.
    try:
        data = json.loads(text)
        return data if isinstance(data, list) else [data]
    except json.JSONDecodeError:
        out = []
        for line in text.splitlines():
            line = line.strip()
            if line:
                try:
                    out.append(json.loads(line))
                except json.JSONDecodeError:
                    pass
        return out


def report_for(f: dict) -> tuple:
    info = f.get("info", {}) or {}
    name = info.get("name", f.get("template-id", "Unknown finding"))
    sev = (info.get("severity") or "unknown").lower()
    host = f.get("host", "")
    matched = f.get("matched-at", host)
    desc = info.get("description", "").strip()
    remediation = info.get("remediation", "").strip()
    refs = info.get("reference") or []
    if isinstance(refs, str):
        refs = [refs]
    tags = info.get("tags") or []
    if isinstance(tags, str):
        tags = [t.strip() for t in tags.split(",")]
    curl = f.get("curl-command", "").strip()
    extracted = f.get("extracted-results") or []

    md = f"""# {name}

| Field | Value |
|-------|-------|
| **Severity** | {sev.upper()} |
| **Asset** | `{host}` |
| **Location** | {matched} |
| **Template** | `{f.get('template-id','')}` |
| **Tags** | {', '.join(tags) if tags else '-'} |
| **Date** | {date.today().isoformat()} |

## Summary
{desc or '_Describe the vulnerability in one or two sentences._'}

## Steps to reproduce
1. Navigate to / send a request to `{matched}`.
2. _Fill in the exact manual steps you used to confirm this._
3. Observe the result described below.

"""
    if curl:
        md += f"### Proof of concept (request)\n```bash\n{curl}\n```\n\n"
    if extracted:
        md += "### Extracted evidence\n```\n" + "\n".join(str(x) for x in extracted) + "\n```\n\n"
    md += f"""## Impact
_State the concrete security impact. What can an attacker do? Why does it matter
to this specific application? Generic template text is not enough — tie it to
real risk, or the report will be closed as informational._

## Remediation
{remediation or '_Recommend a concrete fix._'}

## References
""" + ("\n".join(f"- {r}" for r in refs) if refs else "- _none_") + f"""

---
> ⚠️ DRAFT — auto-generated from a nuclei finding. **Verify manually before
> submitting.** Scanners produce false positives; confirm the issue is real,
> in-scope, and not a duplicate. Severity above is the template's default —
> re-rate it for this target's real impact.
"""
    return name, sev, md


def main():
    if len(sys.argv) < 2:
        print(__doc__)
        sys.exit(1)
    arg = sys.argv[1]
    if os.path.isdir(arg):
        cand = os.path.join(arg, "nuclei-findings.json")
        if not os.path.isfile(cand):
            print(f"ERROR: no nuclei-findings.json in {arg}", file=sys.stderr)
            sys.exit(1)
        json_path = cand
    else:
        json_path = arg

    run_dir = os.path.dirname(os.path.abspath(json_path))
    findings = load_findings(json_path)
    if not findings:
        print("No findings to report (file empty or no valid JSON).")
        sys.exit(0)

    findings.sort(key=lambda f: SEV_ORDER.get((f.get("info", {}).get("severity") or "unknown").lower(), 5))

    reports_dir = os.path.join(run_dir, "reports")
    os.makedirs(reports_dir, exist_ok=True)

    index = ["# Findings index", "", f"Generated {date.today().isoformat()} from `{os.path.basename(json_path)}`.",
             "", "| # | Severity | Finding | Asset | Report |", "|---|----------|---------|-------|--------|"]
    counts = {}
    for i, f in enumerate(findings, 1):
        name, sev, md = report_for(f)
        counts[sev] = counts.get(sev, 0) + 1
        fname = f"{i:02d}-{sev}-{slugify(name)}.md"
        with open(os.path.join(reports_dir, fname), "w", encoding="utf-8") as out:
            out.write(md)
        host = f.get("host", "")
        index.append(f"| {i} | {sev.upper()} | {name} | `{host}` | [{fname}](./{fname}) |")

    summary = ", ".join(f"{counts[s]} {s}" for s in sorted(counts, key=lambda s: SEV_ORDER.get(s, 5)))
    index.insert(3, f"\n**Totals:** {len(findings)} findings ({summary}).\n")
    with open(os.path.join(reports_dir, "index.md"), "w", encoding="utf-8") as out:
        out.write("\n".join(index) + "\n")

    print(f"Wrote {len(findings)} report drafts to: {reports_dir}")
    print(f"Totals: {summary}")
    print("Next: open reports/index.md, VERIFY each finding manually, then submit the real ones.")


if __name__ == "__main__":
    main()
