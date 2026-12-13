# Security Architecture

## 1. Environment Overview

The project runs in an Ubuntu 26.04.1 ARM64 VirtualBox virtual machine.
Kubernetes workloads are managed by a single-node k3s cluster.

## 2. Architecture Components

### Application Layer
- Flask web application deployed as the web workload.
- Two web application pods run in the default namespace.
- The application uses a PostgreSQL database.

### Database Layer
- PostgreSQL runs as the db workload.
- A db-exporter workload provides database monitoring metrics.

### Container and Orchestration Layer
- Docker builds the application container image.
- The application image is deployed through Kubernetes.
- k3s manages pods, deployments, services, and network policies.

### Monitoring Layer
- Prometheus runs in the monitoring namespace.
- Prometheus collects monitoring metrics.
- Prometheus uses its own Kubernetes service account.

## 3. Application Data Flow

1. A user sends a request to the web application.
2. Kubernetes routes traffic to a web application pod.
3. The application communicates with PostgreSQL through the database service.
4. PostgreSQL processes the request and returns data.
5. The application returns the response to the user.

## 4. Security Controls

### Container Security
- Trivy scans container images for vulnerabilities.
- The hardened Dockerfile applies operating system package updates.
- Image findings are compared before and after remediation.

### Kubernetes Network Security
- The db-default-deny NetworkPolicy denies database ingress by default.
- The db-clients policy permits approved web and database-exporter traffic on TCP port 5432.
- Unauthorized same-namespace and cross-namespace connections are tested.

### Identity and Access Management
- Kubernetes service account permissions are evaluated using kubectl auth can-i.
- The default service account and Prometheus service account are tested.
- Access to secrets and pod creation is restricted in the tested permissions.

### Configuration and Secret Security
- Trivy scans Kubernetes manifests.
- Checkov scans the Kubernetes Terraform configuration.
- Gitleaks scans Git history for exposed secrets.

## 5. Evidence and Governance

Security evidence is stored under:
capstone/cybersecurity-governance/evidence/

The collect-evidence.sh script performs repeatable security scans and saves results in timestamped directories.

The control matrix, risk register, and security policies document governance requirements and remediation responsibilities.
