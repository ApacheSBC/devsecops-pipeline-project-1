"""Reject tool crashes and require structured evidence of a detected finding."""
import json
import sys
from pathlib import Path


def qualifying(kind, report):
    if kind == "bandit":
        return [r for r in report["results"] if r["issue_severity"] in {"MEDIUM", "HIGH"}]
    if kind == "gitleaks":
        return [r for r in report if r["RuleID"] == "nexus-synthetic-control"]
    key = "Misconfigurations" if kind == "iac" else "Vulnerabilities"
    return [
        finding
        for result in report.get("Results", [])
        for finding in result.get(key, []) or []
        if finding.get("Severity") in {"HIGH", "CRITICAL"}
        and (kind != "iac" or finding.get("Status") == "FAIL")
    ]


def main():
    kind, code, path = sys.argv[1:]
    if int(code) != 1:
        raise SystemExit(f"{kind}: expected policy rejection (1), got {code}")
    findings = qualifying(kind, json.loads(Path(path).read_text()))
    if not findings:
        raise SystemExit(f"{kind}: no qualifying structured finding; rejection unverified")
    print(f"{kind}: negative control rejected ({len(findings)} qualifying findings)")


if __name__ == "__main__":
    main()
