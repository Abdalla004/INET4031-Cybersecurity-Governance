# Harborlight Logistics - Cybersecurity Risk Register

Risk score = Likelihood × Impact.
Scale: 1 (Low) to 5 (Very High).

| ID | Risk | Likelihood | Impact | Score | Owner | Treatment |
|---|---|---:|---:|---:|---|---|
| R01 | Remaining HIGH vulnerabilities in the container image could be exploited. | 4 | 4 | 16 | Sam Whitfield | Mitigate: monitor for fixed package versions and rebuild the image when fixes become available. |
| R02 | Container image uses a mutable tag instead of an immutable digest. | 3 | 4 | 12 | Sam Whitfield | Mitigate: use image digests and verify image provenance. |
| R03 | Image pull policy is not Always, potentially allowing an outdated local image. | 3 | 3 | 9 | Sam Whitfield | Mitigate: configure an appropriate pull policy for the deployment. |
| R04 | Container root filesystem is not configured as read-only. | 3 | 4 | 12 | Sam Whitfield | Mitigate: enable a read-only root filesystem and test application compatibility. |
| R05 | Kubernetes secrets are exposed to containers through environment variables. | 3 | 4 | 12 | Sam Whitfield | Mitigate: use mounted secret files and restrict secret access. |
| R06 | Deployment lacks a liveness probe, potentially delaying recovery from an unhealthy application. | 3 | 3 | 9 | Sam Whitfield | Mitigate: configure and test a liveness probe. |
| R07 | Workloads use the default namespace, reducing administrative separation. | 3 | 3 | 9 | Sam Whitfield | Mitigate: deploy application workloads into a dedicated namespace. |
| R08 | Application uses the default ServiceAccount rather than a dedicated least-privilege identity. | 3 | 4 | 12 | Sam Whitfield | Mitigate: create a dedicated ServiceAccount and assign only required permissions. |
| R09 | Security evidence and control documentation may become outdated before an audit. | 3 | 4 | 12 | Elena Brandt | Mitigate: run the evidence collection process regularly and review the control matrix. |
| R10 | Remediation work may require engineering time or resources not currently allocated. | 3 | 3 | 9 | Marcus Reyes | Mitigate: prioritize remediation by risk score and approve resources for high-priority findings. |

## Risk Review

- Highest priority: R01, remaining HIGH image vulnerabilities (score 16).
- R02, R04, R05, and R08 require remediation planning (score 12).
- No CRITICAL image vulnerabilities were reported in the saved Trivy after-scan.
- The Trivy database did not list fixed versions for the remaining HIGH findings at scan time.
- Risk owners are responsible for tracking their assigned treatments.
- Elena Brandt coordinates compliance evidence and risk review.
