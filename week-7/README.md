# Week 7 Lab: Continuous Delivery from Git

## Overview
This lab sets up a pull-based deployment workflow using Git, a deployment script, OpenTofu, Helm, and Kubernetes.

## Deployment Gate
The workflow definition is stored in `.github/workflows/deploy-gate.yml`.
It defines OpenTofu and Helm validation jobs. In this lab environment, GitHub Actions runs were unavailable: no workflow runs could be retrieved using the GitHub CLI. Therefore, a successful or failed automated gate run could not be verified.

## Pull-Based Deployment
The deployment script is `week-7/deploy.sh`. It fetches the latest commit from `origin/main`, checks the deployment gate status, and includes safeguards for the current branch, uncommitted tracked changes, and local commits not present on the remote branch.

The script reported `WAITING: no deploy gate run found for this commit` because no Actions run was available. The guard was also tested with an uncommitted configuration change and correctly reported `SKIPPED: tracked files have uncommitted changes`.

## Manual Configuration Test
Because the automated gate was unavailable, the configuration was tested manually.

- Scaled the Kubernetes `web` deployment from two replicas to three.
- Updated Prometheus retention from `2d` to `3d`.
- Verified that the web deployment reached `3/3` and the running pods were healthy.
- Verified Prometheus Helm values showed `retention: 3d`.

## Rollback
After testing, the live configuration was restored:

- Scaled the Kubernetes `web` deployment back to two replicas.
- Restored Prometheus retention to `2d`.
- Verified the `web` deployment was `2/2`, the database deployment was `1/1`, Prometheus retention was `2d`, and the database and web pods were running.

## Limitations
The live configuration changes were applied manually because GitHub Actions runs were unavailable in the university GitHub Enterprise environment. This means the lab's automated gate and end-to-end gated deployment could not be fully demonstrated. No claim is made that the automated workflow passed.
