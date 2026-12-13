
# Harborlight Logistics – Cybersecurity Risk Register

## 1. Purpose and Scoring Method

This risk register documents cybersecurity risks identified during the Harborlight Logistics Kubernetes security assessment. It records the inherent risk before remediation, mitigation activities, and residual risk after implemented controls.

**Risk score = Likelihood × Impact**

Both likelihood and impact use a scale from 1 to 5:

| Score | Rating |
|---:|---|
| 1–4 | Low |
| 5–9 | Moderate |
| 10–16 | High |
| 17–25 | Critical |

- **Inherent risk:** Estimated risk before mitigation.
- **Residual risk:** Estimated risk remaining after implemented mitigation.
- **Planned:** Mitigation has been identified but has not yet been implemented and verified.
- **Partially implemented:** Some remediation has been completed, but the risk remains.
- **Implemented and tested:** The control has been implemented and supporting evidence has been collected.

The scores represent project risk assessments, not measured probabilities. Residual scores are based on the available project evidence and should be reassessed as additional remediation is completed.

## 2. Risk Register – Before and After Remediation

| ID | Identified Risk | Inherent L | Inherent I | Inherent Score | Mitigation / Security Control | Residual L | Residual I | Residual Score | Status |
|---|---|---:|---:|---:|---|---:|---:|---:|---|
| R01 | Remaining HIGH vulnerabilities in the container image could be exploited. | 4 | 4 | 16 | Built and scanned a separate hardened test image. Monitor remaining vulnerabilities and rebuild when fixes become available. | 3 | 4 | 12 | Partially implemented |
| R02 | Container image uses a mutable tag instead of an immutable digest. | 3 | 4 | 12 | Use immutable image digests and verify image provenance. | 3 | 4 | 12 | Planned |
| R03 | Image pull policy is not Always, potentially allowing an outdated local image. | 3 | 3 | 9 | Configure an appropriate image pull policy and verify deployment behavior. | 3 | 3 | 9 | Planned |
| R04 | Container root filesystem is not configured as read-only. | 3 | 4 | 12 | Enable a read-only root filesystem and test application compatibility. | 3 | 4 | 12 | Planned |
| R05 | Kubernetes secrets are exposed to containers through environment variables. | 3 | 4 | 12 | Use mounted secret files and restrict secret access. | 3 | 4 | 12 | Planned |
| R06 | Deployment lacks a liveness probe, potentially delaying recovery from an unhealthy application. | 3 | 3 | 9 | Configure and test an appropriate liveness probe. | 3 | 3 | 9 | Planned |
| R07 | Workloads use the default namespace, reducing administrative separation. | 3 | 3 | 9 | Deploy application workloads into a dedicated namespace. | 3 | 3 | 9 | Planned |
| R08 | Application uses the default ServiceAccount rather than a dedicated least-privilege identity. | 3 | 4 | 12 | Test ServiceAccount permissions and restrict unnecessary Kubernetes API access. | 2 | 4 | 8 | Partially implemented |
| R09 | Security evidence and control documentation may become outdated before an audit. | 3 | 4 | 12 | Implement repeatable evidence collection and maintain the control matrix and security documentation. | 2 | 3 | 6 | Implemented and tested |
| R10 | Remediation work may require engineering time or resources not currently allocated. | 3 | 3 | 9 | Prioritize remediation by risk score and allocate resources for high-priority findings. | 3 | 3 | 9 | Planned |
| R11 | Unauthorized workloads could access the database through unrestricted network traffic. | 4 | 5 | 20 | Implement and test Kubernetes NetworkPolicies to restrict database ingress to authorized workloads. | 1 | 5 | 5 | Implemented and tested |

## 3. Risk Remediation Evidence

### R01 – Container Image Vulnerabilities

Trivy was used to scan the original application image and a separately built hardened test image.

| Severity | Before | After |
|---|---:|---:|
| CRITICAL | 0 | 0 |
| HIGH | 53 | 50 |
| MEDIUM | 106 | 79 |
| LOW | 83 | 81 |
| UNKNOWN | 17 | 14 |
| **Total** | **259** | **224** |

Total vulnerability findings decreased by 35, approximately 13.5%. HIGH findings decreased by 3.

The hardened image was tested separately and was not deployed to the running Kubernetes application. Remaining HIGH findings are tracked for future remediation.

**Evidence:** `docs/image-remediation.md`, `evidence/trivy-image-before.json`, and `evidence/trivy-image-after.json`.

### R08 – Kubernetes RBAC and ServiceAccount Permissions

ServiceAccount permissions were tested using Kubernetes authorization checks.

Results:
- The default ServiceAccount was denied permission to get pods, list services, get secrets, and create pods.
- The Prometheus ServiceAccount was allowed to get pods and list services but denied access to secrets and permission to create pods.

These results demonstrate that the tested identities have restrictions on sensitive Kubernetes operations. A dedicated application ServiceAccount has not been implemented, so this risk remains partially addressed.

**Evidence:** `evidence/rbac-tests.txt`.

### R09 – Security Evidence and Audit Readiness

A repeatable evidence collection script was created and executed successfully. It generates timestamped evidence containing:

- Trivy container image scan results.
- Trivy Kubernetes manifest scan results.
- Gitleaks Git history scan results.
- Checkov Terraform configuration scan results.
- Kubernetes RBAC test results.
- NetworkPolicy configuration.
- Kubernetes workload status.

The successful execution demonstrates a repeatable process for collecting security evidence and supporting future reviews.

**Evidence:** `collect-evidence.sh` and `evidence/run-20261213-213749/`.

### R11 – Unauthorized Database Access

Kubernetes NetworkPolicies were configured and tested to restrict database access.

The tests demonstrated:
1. Unauthorized same-namespace traffic to the database was blocked.
2. Authorized web application traffic to the database was allowed.
3. Unauthorized cross-namespace traffic to the database was blocked.

This demonstrates enforcement of network segmentation while preserving required application connectivity.

**Evidence:** `evidence/networkpolicy-tests.txt`, `evidence/db-default-deny.yaml`, and `evidence/run-20261213-213749/networkpolicies.yaml`.

## 4. Outstanding Risks and Remediation Priorities

The following risks still require implementation and verification:

1. **R02 – Immutable image references:** Move from mutable image tags to verified image digests.
2. **R04 – Read-only filesystem:** Configure container filesystem restrictions.
3. **R05 – Kubernetes secrets:** Improve secret handling and reduce exposure through environment variables.
4. **R03 – Image pull policy:** Configure and validate an appropriate pull policy.
5. **R06 – Liveness probes:** Add application health checks.
6. **R07 – Namespace separation:** Move workloads into a dedicated namespace.
7. **R08 – Dedicated ServiceAccount:** Create and validate an application-specific least-privilege identity.
8. **R10 – Remediation resources:** Allocate engineering time to address outstanding security findings.

R01 also remains open because the hardened test image still contains HIGH-severity findings.

## 5. Risk Ownership

| Owner | Responsibility |
|---|---|
| Sam Whitfield | Container image security, vulnerability remediation, and Kubernetes workload hardening |
| Elena Brandt | Compliance evidence, security documentation, and risk review |
| Marcus Reyes | Remediation prioritization and resource allocation |

Risk owners are responsible for tracking assigned treatments and updating the register when remediation is completed and verified.

## 6. Overall Risk Assessment

The assessment identified risks involving container vulnerabilities, Kubernetes configuration, identity and access management, network access, and audit readiness.

Several controls were implemented and validated through testing. These include container image hardening, RBAC permission checks, NetworkPolicy enforcement, and automated security evidence collection.

The assessment also identified outstanding configuration weaknesses that require further remediation. These risks remain documented rather than being marked as resolved without supporting evidence.

The risk register will continue to be updated as the project progresses through the remaining development and security validation activities.
