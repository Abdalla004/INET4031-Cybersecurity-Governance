# Week 8 – Security Hardening and Shifting Left

## Overview

This lab hardens the Kubernetes workload, restricts database network access, and documents security verification.

## Part 2 – File Permissions

Reviewed listening ports and sensitive file permissions.

Updated permissions to protect sensitive files:
- Home directory: 750
- Kubernetes configuration: 600
- Deployment log: 600
- Terraform variables file: 600
- Terraform state files: 600

## Part 3 – Workload Hardening

Updated the Kubernetes Terraform configuration.

### Web Deployment
- Runs as a non-root user (UID 10001).
- Disables privilege escalation.
- Drops all Linux capabilities.
- Defines CPU and memory requests and limits.
- Retains two web replicas.

### Database Deployment
- Defines CPU and memory requests and limits.
- Preserves the existing database persistent volume claim.

### Network Policy
Created `db-from-web-only` to restrict database ingress:
- Only pods labeled `app=web` can connect to the database.
- Only TCP port 5432 is allowed.

### Verification Results
- Web pods: Running (2 replicas).
- Database pod: Running.
- Web container identity: UID 10001.
- Web application HTTP response: 200.
- Unauthorized database connection test: Blocked.
- Authorized web-labeled database connection test: Successful.
- Database PVC: Bound (1 GiB).

## Part 4 – GitHub Actions

GitHub Actions is disabled by the repository or organization settings. Repository administration permissions did not allow the feature to be enabled.

The automated security workflow could not be executed. No passing or failing workflow result is claimed.

## Part 5–9 – Remaining Workflow Tasks

GitHub Actions-dependent approval, ruleset enforcement, and workflow verification could not be completed because Actions is disabled.

The deployment script was updated locally to:
- Save an OpenTofu plan before applying changes.
- Display the plan for review.
- Block plans containing resource deletions or replacements.
- Require explicit manual approval before applying a safe plan.

The script passed Bash syntax validation. It was not executed because the GitHub Actions deployment gate is unavailable.

## Files Updated

- `week-5/web.tf`
- `week-5/db.tf`
- `week-5/network.tf`

## Security Notes

Terraform state files, backup files, and variable files contain sensitive information and must not be committed to Git.
