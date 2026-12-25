# Security design and remediation

## Scenario and trust boundaries

NexusCore is fictional. A developer submits changes to GitHub; CI tests the Python service and inspects source, dependencies, Terraform and container artifacts. The application handles local synthetic requests, never real transactions. The AWS reference is only evaluated offline; CI has no cloud identity or deployment permissions.

| Original weakness | Reference control | Evidence |
|---|---|---|
| Concatenated SQL | Bound parameters and temporary in-memory demo database | User lookup and injection regression tests |
| Shell execution with user input | No shell or network calls; loopback simulation only | Local and invalid host tests |
| User input in executable template | Fixed autoescaped template, data passed separately | Template expression and markup regression |
| Unsafe YAML loading | Safe loader, size bound, scalar mapping restriction, no aliases/anchors | Accepted scalar and rejected invalid configuration tests |
| User-controlled file path | Fixed allowlisted synthetic document; no filesystem reads | File allowlist/traversal tests |
| Debug and public bind | Loopback bind, debug off; no public deployment | Source and container smoke test |
| Old dependencies | Pinned current application dependency set and vulnerability gate | Trivy dependency report |
| Excessive container privileges | Reduced base, non-root UID, exec-form command | Container smoke test and image scan |
| Public AWS access, unencrypted storage | Private S3, encrypted storage, key rotation, private EC2, IMDSv2 and no SG traffic | Trivy IaC report and mock plan test |
| Hardcoded demo credential strings | Removed from current code; redacted Gitleaks candidate-tree scan | Secret scan and temporary synthetic marker |

## Limitations

This lab deliberately does not implement authentication, real transactions, production service routing, cloud provisioning, production monitoring, or live incident response. The mock provider cannot establish that a real subnet is private or actually deploy infrastructure. Container base tag resolution is recorded in CI, but vulnerabilities may change over time. Packaging tools used during image construction are removed from the runtime filesystem; runtime scans do not certify every historical layer or ephemeral build tool. Scanners can miss flaws; these tests are targeted examples, not exhaustive security assurance. Original Git commits still retain deliberate vulnerable examples and placeholder strings; no history rewrite is claimed.
