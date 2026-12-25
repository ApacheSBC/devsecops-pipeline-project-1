"""Summarise qualifying image findings without hiding the scanner exit status."""
import json
import sys
from pathlib import Path

report = json.loads(Path(sys.argv[1]).read_text())
findings = [v for r in report.get("Results", []) for v in r.get("Vulnerabilities", []) or []]
print(f"Image HIGH/CRITICAL findings: {len(findings)}")
for v in findings:
    print(" | ".join(str(v.get(k, "")) for k in (
        "VulnerabilityID", "Severity", "PkgName", "InstalledVersion", "FixedVersion"
    )))
