#!/usr/bin/env bash
# All controls are generated outside the candidate tree; none is run or deployed.
set -euo pipefail
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
mkdir -p reports "$tmp/sast" "$tmp/sca" "$tmp/iac" "$tmp/secret"
cat > "$tmp/sast/fixture.py" <<'PY'
import subprocess
def fixture():
    subprocess.run("echo fixture", shell=True)
PY
printf 'Flask==2.0.1\nPyYAML==5.4.1\nurllib3==1.26.5\n' > "$tmp/sca/requirements.txt"
cat > "$tmp/iac/main.tf" <<'HCL'
resource "aws_s3_bucket" "fixture" {
  bucket = "nexuscore-negative-fixture-never-deploy"
}
resource "aws_s3_bucket_public_access_block" "fixture" {
  bucket                  = aws_s3_bucket.fixture.id
  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}
HCL
python - "$tmp/secret/fixture.txt" <<'PY'
import secrets
import sys
from pathlib import Path
Path(sys.argv[1]).write_text("NEXUSLAB-" + secrets.token_hex(16) + "\n")
PY
rc=0
bandit -r "$tmp/sast" -ll -ii -f json -o reports/negative-sast.json || rc=$?
python scripts/verify_negative.py bandit "$rc" reports/negative-sast.json
rc=0
trivy fs --scanners vuln --severity HIGH,CRITICAL --exit-code 1 --format json --output reports/negative-sca.json "$tmp/sca" || rc=$?
python scripts/verify_negative.py sca "$rc" reports/negative-sca.json
rc=0
trivy config --severity HIGH,CRITICAL --exit-code 1 --format json --output reports/negative-iac.json "$tmp/iac" || rc=$?
python scripts/verify_negative.py iac "$rc" reports/negative-iac.json
rc=0
gitleaks dir --config .gitleaks.toml --redact=100 --report-format json --report-path reports/negative-secret.json "$tmp/secret" || rc=$?
python scripts/verify_negative.py gitleaks "$rc" reports/negative-secret.json
