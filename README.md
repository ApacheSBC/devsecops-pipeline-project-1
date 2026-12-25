# NexusCore — DevSecOps security pipeline case study

A fictional fintech portfolio exercise adapted from a Cyber Agoge bootcamp lab. The scenario demonstrates how automated security checks evaluate a small Python web service, container image and AWS Terraform configuration before release. NexusCore is not a real client; there is no production deployment, real transaction data, or claimed business impact.

[![NexusCore DevSecOps Pipeline](https://github.com/ApacheSBC/devsecops-pipeline-project-1/actions/workflows/devsecops-pipeline.yml/badge.svg)](https://github.com/ApacheSBC/devsecops-pipeline-project-1/actions/workflows/devsecops-pipeline.yml)

## Security pipeline

```mermaid
flowchart LR
    A[Push / pull request] --> T[Application regression tests]
    A --> S[Bandit SAST]
    A --> D[Trivy dependency scan]
    A --> I[Trivy IaC scan]
    A --> G[Gitleaks candidate-tree scan]
    A --> F[Offline Terraform plan tests]
    A --> B[Build and smoke-test container]
    B --> C[Trivy image scan]
    N[Isolated synthetic negative controls] --> V[Validate scanner rejection]
    T --> Z[CI result and evidence]
    S --> Z
    D --> Z
    I --> Z
    G --> Z
    F --> Z
    C --> Z
    V --> Z
```

| Gate | Policy |
|---|---|
| Application tests | All regression tests must pass |
| SAST — Bandit | Medium/high severity and medium/high confidence findings fail |
| SCA — Trivy | High or critical dependency findings fail |
| IaC — Trivy | High or critical configuration findings fail |
| Secret scanning — Gitleaks | Any finding in the current tracked candidate tree fails; reports redacted |
| Container — Trivy | High or critical image findings fail; build records base digest and image ID |
| Terraform | Format, validation and mock-provider plan tests must pass |
| Negative controls | Four scanners must reject temporary isolated fixtures and return real structured findings |

The original workflow used CodeQL and uploaded SARIF to code scanning; this revision uses Bandit as an explicit blocking Python SAST gate and publishes downloadable JSON evidence without requiring security-events write access. GitHub Actions checks can fail a run; repository branch-protection enforcement is not claimed or changed.

## Run locally

Requires Python 3.13 (the CI runtime).

```bash
python -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
python -m unittest discover -s tests -v
python src/vulnerable_app.py
```

Open http://127.0.0.1:5000/health. Use only synthetic input. The historical filename is retained; the current reference is hardened. The endpoint exercise uses a temporary SQLite fixture, safe template/YAML handling, simulated loopback connectivity and an allowlisted document. It has no persistent database, real credentials or payment processing. The container is built and smoke-tested in CI without networking; no public service is exposed. Build-only pip and setuptools are removed from the runtime filesystem after dependency installation.

## Evidence and boundaries

- [GitHub Actions runs](https://github.com/ApacheSBC/devsecops-pipeline-project-1/actions) are the source of actual scan/test outcomes. Reports are retained for 30 days.
- [Security design and remediation](docs/security-design.md) maps the original weaknesses to controls and tests.
- Terraform is an offline reference, checked using a mock AWS provider; no AWS credentials, provisioning or deploy stage.
- Negative fixtures are generated temporarily for scanning and are not installed, executed or deployed. A scanner exit code alone is insufficient: structured evidence must confirm the expected rejection.
- The candidate-tree secret check does not erase historical blobs or prove they contain no secrets. Prior demo placeholder strings should not be reused.
- Vulnerability results are point-in-time. This is not a production-ready banking application, compliance assessment or independent penetration test.
