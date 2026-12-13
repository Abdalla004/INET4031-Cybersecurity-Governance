#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO="$(cd "$ROOT/../.." && pwd)"
STAMP="$(date +%Y%m%d-%H%M%S)"
OUT="$ROOT/evidence/run-$STAMP"

mkdir -p "$OUT"

echo "Starting security evidence collection"
echo "Date: $(date)"
echo "Output: $OUT"

echo "1. Exporting Docker image"
sudo docker save docker.io/library/week-4-web:v2 -o "$OUT/week-4-web.tar"
sudo chown "$USER":"$USER" "$OUT/week-4-web.tar"

echo "2. Trivy container image scan"
trivy image --input "$OUT/week-4-web.tar" \
  --format json \
  --output "$OUT/trivy-image.json"

rm "$OUT/week-4-web.tar"

echo "3. Trivy Kubernetes manifest scan"
trivy config --format json \
  --output "$OUT/trivy-manifests.json" \
  "$ROOT/evidence/k8s-manifests-before.yaml"

echo "4. Gitleaks full Git history scan"
gitleaks git "$REPO" \
  --config "$REPO/.gitleaks.toml" \
  --report-format json \
  --report-path "$OUT/gitleaks-history.json" \
  --redact || echo "Review Gitleaks report."

echo "5. Checkov Terraform scan"
"$HOME/cybersecurity-governance-venv/bin/checkov" -f "$REPO/week-5/web.tf" \
  --output json --soft-fail > "$OUT/checkov-terraform.json"

echo "6. Kubernetes RBAC checks"
{
  echo "Kubernetes RBAC Authorization Tests"
  echo "Date: $(date)"
  for IDENTITY in \
    "system:serviceaccount:default:default" \
    "system:serviceaccount:monitoring:prometheus-server"
  do
    echo "IDENTITY: $IDENTITY"
    for ACTION in "get pods" "list services" "get secrets" "create pods"
    do
      set -- $ACTION
      printf "%s: " "$ACTION"
      kubectl auth can-i "$1" "$2" -n default --as="$IDENTITY" || true
    done
    echo
  done
} > "$OUT/rbac-tests.txt"

echo "7. NetworkPolicy evidence"
kubectl get networkpolicies -n default -o yaml \
  > "$OUT/networkpolicies.yaml"

echo "8. Kubernetes workload status"
kubectl get pods -n default -o wide \
  > "$OUT/pod-status.txt"

echo "Evidence collection completed successfully."
echo "Reports saved in: $OUT"
