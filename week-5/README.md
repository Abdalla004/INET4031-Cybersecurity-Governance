# Week 5: Infrastructure as Code with OpenTofu

## Overview
This lab uses OpenTofu to manage a Flask IT Helpdesk Incident Tracker and PostgreSQL database running in Kubernetes.

## Infrastructure
- Kubernetes ConfigMap for application configuration
- Kubernetes Secret for application credentials
- PostgreSQL Deployment and Service
- PersistentVolumeClaim for database storage
- Flask web Deployment and Service

## Requirements
- OpenTofu
- Docker
- Kubernetes cluster
- kubectl

## Setup
1. Copy `terraform.tfvars.example` to `terraform.tfvars`.
2. Update the variable values for the lab environment.
3. Initialize OpenTofu:

   `tofu init`

4. Format and validate the configuration:

   `tofu fmt`

   `tofu validate`

5. Review the planned changes:

   `tofu plan`

6. Apply the configuration:

   `tofu apply`

7. Verify the Kubernetes resources:

   `kubectl get deployments,pods,services,pvc`

## Application Access
Use the OpenTofu output for the port-forward command, then open `http://localhost:8080` in your browser. If Kubernetes runs inside a VM, an SSH tunnel may be needed to access the application from the host computer.

## Drift Demonstration
The lab changed the web Deployment replica count, used `tofu plan` to review the change, manually scaled the Deployment to demonstrate drift, and used OpenTofu to restore the configured replica count.

## Database Persistence
A test ticket was created in the Incident Tracker. After the web Pods were restarted, the ticket remained visible, demonstrating persistence in the PostgreSQL database.

## Security and Git
Do not commit `terraform.tfvars`, `.env`, Terraform/OpenTofu state files, or the `.terraform/` directory. Use `terraform.tfvars.example` as the template for variable values.
