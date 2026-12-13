## How to Run This

### 1. Activate the security environment

    source ~/cybersecurity-governance-venv/bin/activate

### 2. Verify Kubernetes

    kubectl get nodes
    kubectl get pods -A

### 3. Run evidence collection

    ./capstone/cybersecurity-governance/collect-evidence.sh

### 4. Review generated evidence

Reports are saved in timestamped directories under:

    capstone/cybersecurity-governance/evidence/

## Documentation

- Architecture: capstone/cybersecurity-governance/ARCHITECTURE.md
- Runbook: capstone/cybersecurity-governance/RUNBOOK.md
- QA Report: capstone/cybersecurity-governance/docs/qa-report-final.md
- Risk Register: capstone/cybersecurity-governance/risk-register.md
- Image Remediation: capstone/cybersecurity-governance/docs/image-remediation.md
- Rebuild Gaps: capstone/cybersecurity-governance/REBUILD-GAPS.md
- Individual Reflection: capstone/cybersecurity-governance/INDIVIDUAL-REFLECTION.md
- Control Matrix: capstone/cybersecurity-governance/controls.csv

## Scope and Limitations

Validation was performed in a local single-node k3s environment. Kubernetes manifest scans covered exported resources from the default namespace. The local environment did not contain a flask-app service account, so the available default and Prometheus service accounts were tested instead.

Remaining image vulnerabilities and Checkov findings are documented in the project risk register and supporting reports.
