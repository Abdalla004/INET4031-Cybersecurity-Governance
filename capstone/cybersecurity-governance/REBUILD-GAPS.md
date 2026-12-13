# Rebuild Gaps and Outstanding Security Items

## 1. Environment

The project was validated in a local Ubuntu 26.04.1 ARM64 VirtualBox VM using a single-node k3s cluster.

A rebuild requires:
- Ubuntu VM with compatible architecture.
- Docker and k3s.
- kubectl.
- Python security virtual environment.
- Trivy, Gitleaks, Checkov, and required utilities.
- Project repository and application source files.

Installed tool versions are documented in TOOL-VERSIONS.txt.

## 2. Rebuild Procedure

1. Clone the project repository.
2. Start and verify Docker and k3s.
3. Activate the Python security environment.
4. Verify installed security tools.
5. Build the application image using the application Dockerfile.
6. Deploy the application and database workloads.
7. Apply the required Kubernetes NetworkPolicies.
8. Verify application and database connectivity.
9. Run collect-evidence.sh.
10. Review the timestamped evidence reports.

## 3. Known Environment Limitations

### Service Account Difference
The local cluster did not contain a flask-app service account. RBAC testing used the default service account and the Prometheus service account instead.

### Manifest Scan Scope
Trivy manifest scans covered exported resources from the default namespace, not every resource in the cluster.

### Local Image Availability
The application image was built and tested locally. A clean rebuild must build or otherwise make the image available to the k3s container runtime.

## 4. Outstanding Security Findings

### Container Image
HIGH findings decreased from 53 to 50, a reduction of 3 through image remediation. No CRITICAL findings remained.

Remaining HIGH findings require continued vulnerability monitoring. Trivy's current database did not list fixed versions for the remaining findings.

### Terraform Configuration
Checkov identified seven failed checks:
- Image pull policy should be Always.
- Container filesystem should be read-only.
- Secrets should preferably be mounted as files.
- Default namespace should not be used.
- Container image should use a digest.
- Liveness probe should be configured.

These findings remain documented for future remediation.

## 5. Rebuild Verification

After rebuilding, verify:
- Kubernetes node is Ready.
- Application and database pods are Running.
- Application-to-database connectivity works.
- Unauthorized database traffic is blocked.
- Approved application traffic is allowed.
- Security evidence collection completes successfully.

## 6. Conclusion

The local environment successfully completed the documented security tests. A rebuild in a different environment may require adjustments to image availability, service account names, and Kubernetes configuration.

Outstanding security findings are recorded in the risk register and should be addressed through the vulnerability management process.
