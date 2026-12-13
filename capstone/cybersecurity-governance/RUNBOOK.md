# Security Operations Runbook

## Environment
- Operating system: Ubuntu 26.04.1 LTS, ARM64
- Virtualization: VirtualBox
- Kubernetes: k3s v1.36.5+k3s1
- Container runtime: containerd

## Activate Security Tools
Run from the repository root:

    source ~/cybersecurity-governance-venv/bin/activate

## Verify Environment

    kubectl get nodes -o wide
    kubectl get pods -A
    docker --version
    trivy --version
    gitleaks version
    checkov --version

## Run Evidence Collection

    ./capstone/cybersecurity-governance/collect-evidence.sh

The script creates a timestamped evidence directory under:
capstone/cybersecurity-governance/evidence/

It collects:
- Trivy container image scan
- Trivy Kubernetes manifest scan
- Gitleaks full Git history scan
- Checkov Terraform scan
- Kubernetes RBAC authorization checks
- NetworkPolicy configuration
- Kubernetes pod status

## Review Results

Review the generated JSON reports and text files.

Important evidence:
- trivy-image-before.json
- trivy-image-after.json
- trivy-manifests-before.json
- trivy-manifests-after.json
- gitleaks-history.json
- rbac-tests.txt
- networkpolicy-tests.txt

## Kubernetes Security Verification

    kubectl get networkpolicies -n default
    kubectl get pods -n default

## Troubleshooting
- If kubectl cannot connect, verify that k3s is running.
- If Docker permission is denied, use sudo for Docker commands.
- If a scan fails, inspect the terminal output and generated report.
- If a pod is not ready, use kubectl describe pod to investigate.

## Evidence Handling
Keep timestamped scan reports for comparison.
Do not include credentials or secrets in evidence files.
