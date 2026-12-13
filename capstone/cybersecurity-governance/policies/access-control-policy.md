# Harborlight Logistics
## Access Control and Identity Management Policy

**Policy Owner:** Elena Brandt, Compliance Officer
**Technical Owner:** Sam Whitfield, Platform Team Lead
**Review Frequency:** Annually

### Purpose
Ensure that access to Harborlight systems, applications, and data is restricted to authorized users and services.

### Policy Requirements
1. All access must be authorized and assigned according to job responsibilities.
2. Apply the principle of least privilege to users and Kubernetes ServiceAccounts.
3. Do not use default ServiceAccounts for production workloads when dedicated identities are appropriate.
4. Grant only the Kubernetes permissions required for each workload.
5. Review access permissions regularly and remove unnecessary access.
6. Protect credentials and Kubernetes Secrets from unauthorized disclosure.
7. Record and investigate unauthorized access attempts.

### Responsibilities
- Compliance Officer: Review access controls and maintain audit evidence.
- Platform Team Lead: Implement and review technical access restrictions.
- System owners: Approve access based on business need.

### Compliance
Access control violations must be reported and addressed through the organization's security incident process.
