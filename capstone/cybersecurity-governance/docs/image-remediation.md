# Container Image Vulnerability Remediation

## Objective
Reduce vulnerabilities in the application container image and preserve
before-and-after scan evidence.

## Images and method
- Original image: week-4-web:v2
- Backup image: week-4-web:baseline
- Hardened test image: week-4-web:capstone-test
- Dockerfile: Dockerfile.hardened
- Base image: python:3.12-slim
- Scanner: Trivy

The hardened Dockerfile updates operating-system packages using
apt-get update and apt-get upgrade. Application dependencies remain
Flask 3.0.3 and psycopg2-binary 2.9.9.

The original application Dockerfile and Kubernetes deployment
were not modified.

## Before-and-after scan results

| Severity | Before | After | Change |
|---|---:|---:|---:|
| CRITICAL | 0 | 0 | 0 |
| HIGH | 53 | 50 | -3 |
| MEDIUM | 106 | 79 | -27 |
| LOW | 83 | 81 | -2 |
| UNKNOWN | 17 | 14 | -3 |
| Total | 259 | 224 | -35 |

Total findings decreased by 35, approximately 13.5%.
HIGH findings decreased by 3, approximately 5.7%.

## Remaining HIGH findings

The after-scan identified 12 unique HIGH-severity CVE IDs:

- CVE-2025-69720
- CVE-2026-119373
- CVE-2026-119374
- CVE-2026-119379
- CVE-2026-124709
- CVE-2026-16742
- CVE-2026-54369
- CVE-2026-76642
- CVE-2026-78408
- CVE-2026-78409
- CVE-2026-78410
- CVE-2026-9538

Trivy displayed "No fix listed" for the remaining HIGH package
entries. This means the current scan did not identify a fixed
version. It does not prove that no upstream fix exists.

## Risk treatment

- Monitor Debian security updates and future Trivy results.
- Rebuild and rescan when updated packages become available.
- Review whether affected packages are required by the application.
- Document unresolved findings in the risk register.
- Do not deploy the test image until it has been separately validated.

## Evidence

- evidence/trivy-image-before.json
- evidence/trivy-image-after.json

## Conclusion

The hardened test image reduced total findings from 259 to 224
and HIGH findings from 53 to 50. No CRITICAL findings were
reported in the after-scan. Remaining HIGH findings require
monitoring and risk treatment.
