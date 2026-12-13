# Final Quality Assurance and Security Test Report

## 1. Project Overview

Project: Cybersecurity and Governance Capstone
Environment: Ubuntu 26.04.1 ARM64 VirtualBox VM
Kubernetes: k3s v1.36.5+k3s1
Date: December 13, 2026

This report documents the security validation performed on the application environment, container image, Kubernetes configuration, Git history, and access controls.

## 2. Container Image Vulnerability Testing

Tool: Trivy 0.76.2

Test objective:
Identify container image vulnerabilities and evaluate remediation.

Expected result:
Reduce HIGH or CRITICAL findings after remediation.

Actual result:
- HIGH findings before remediation: 53
- HIGH findings after remediation: 50
- Reduction: 3 HIGH findings
- CRITICAL findings after remediation: 0
- Total findings before: 259
- Total findings after: 224

Result: PASS

Remaining HIGH vulnerabilities were reviewed. Trivy's current database did not list a fixed version for the remaining findings. They are documented as accepted risks in the image remediation report and risk register.

Evidence:
- evidence/trivy-image-before.json
- evidence/trivy-image-after.json
- docs/image-remediation.md

## 3. Kubernetes Manifest Security Testing

Tool: Trivy 0.76.2

Test objective:
Scan Kubernetes resources for security misconfigurations before and after applying the database default-deny NetworkPolicy.

Expected result:
No failed configuration checks or unresolved misconfiguration findings.

Actual result:
Before scan:
- Configuration checks passed: 61
- Failed checks: 0

After scan:
- Misconfiguration findings: 0
- Critical findings: 0
- High findings: 0
- Medium findings: 0
- Low findings: 0

Result: PASS

Scope limitation:
The scans covered exported resources from the default namespace, not every resource in the Kubernetes cluster.

Evidence:
- evidence/k8s-manifests-before.yaml
- evidence/trivy-manifests-before.json
- evidence/k8s-manifests-after.yaml
- evidence/trivy-manifests-after.json
- evidence/trivy-manifests-comparison.txt

## 4. Git History Secret Scanning

Tool: Gitleaks 8.30.1

Test objective:
Scan the full Git history for exposed secrets and credentials.

Expected result:
Zero unresolved secret findings.

Actual result:
- Commits scanned: 19
- Secrets detected: 0

Result: PASS

Evidence:
- evidence/gitleaks-history.json
- evidence/gitleaks-summary.txt

## 5. Kubernetes RBAC Authorization Testing

Tool: kubectl auth can-i

Test objective:
Verify that Kubernetes service accounts have only the permissions required for their roles.

Expected results and actual results:

| Identity | Action | Expected | Actual |
|---|---|---|---|
| default:default | get pods | no | no |
| default:default | list services | no | no |
| default:default | get secrets | no | no |
| default:default | create pods | no | no |
| monitoring:prometheus-server | get pods | yes | yes |
| monitoring:prometheus-server | list services | yes | yes |
| monitoring:prometheus-server | get secrets | no | no |
| monitoring:prometheus-server | create pods | no | no |

Result: PASS

The default service account was denied all four tested actions. The Prometheus service account could read pods and list services but could not read secrets or create pods.

Environment note:
The local VM did not contain a flask-app service account. The actual default and Prometheus service accounts were tested instead. These results represent the identities available in the local environment.

Evidence:
- evidence/rbac-tests.txt

## 6. Kubernetes NetworkPolicy Testing

Test objective:
Verify that unauthorized sources cannot connect to the database while approved application traffic remains available.

Expected and actual results:

| Test | Expected | Actual | Result |
|---|---|---|---|
| Unauthorized same-namespace source to database | BLOCKED | BLOCKED | PASS |
| Authorized web application to database | ALLOWED | ALLOWED | PASS |
| Unauthorized cross-namespace source to database | BLOCKED | BLOCKED | PASS |

The db-default-deny policy denies database ingress by default. The db-clients policy permits approved web and database-exporter traffic on TCP port 5432.

Result: PASS

Evidence:
- evidence/networkpolicy-tests.txt
- evidence/db-default-deny.yaml

## 7. Terraform Configuration Security Testing

Tool: Checkov 3.4.6

Test objective:
Identify security weaknesses in the Kubernetes Terraform configuration.

Actual result:
- Passed checks: 22
- Failed checks: 7
- Skipped checks: 0
- Parsing errors: 0

The findings included:
- Image pull policy should be Always.
- Container filesystem should be read-only.
- Secrets should preferably be mounted as files.
- Default namespace should not be used.
- Container image should use a digest.
- Liveness probe should be configured.

Result: FINDINGS DOCUMENTED

These findings were recorded for remediation and risk treatment. They were not represented as fixed.

Evidence:
- evidence/checkov-terraform-before.json

## 8. Repeatable Evidence Collection

Test objective:
Verify that the evidence collection script runs the security checks and saves timestamped reports.

Expected result:
All collection stages complete successfully in under five minutes.

Actual result:
- Docker image export and Trivy image scan completed.
- Trivy manifest scan completed.
- Gitleaks scan completed.
- Checkov scan completed.
- Eight RBAC checks completed.
- NetworkPolicy configuration exported.
- Kubernetes pod status exported.
- Latest verified execution time: approximately 6 seconds.

Result: PASS

Evidence:
- collect-evidence.sh
- evidence/run-20261213-202044/

## 9. Overall QA Findings

The security tests verified image vulnerability remediation, Kubernetes manifest configuration, Git secret scanning, RBAC permissions, and NetworkPolicy behavior.

Three HIGH image findings were reduced. No CRITICAL image findings remained in the after scan. Gitleaks detected no secrets in the scanned Git history. All three NetworkPolicy connectivity tests behaved as expected.

Checkov identified seven configuration findings that remain documented for remediation.

## 10. Conclusion

The capstone security validation was completed in the local k3s environment. The evidence collection script successfully generated timestamped reports in under five minutes.

Remaining configuration risks are documented in the risk register and should be addressed through the organization's vulnerability management and security governance processes.
