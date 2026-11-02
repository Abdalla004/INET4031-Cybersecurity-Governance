
#!/usr/bin/env bash
# Pull-based deploy for the INET Week 7 lab.

set -Eeuo pipefail

export PATH="/usr/local/bin:/usr/bin:/bin:/snap/bin:$PATH"
export KUBECONFIG="${KUBECONFIG:-$HOME/.kube/config}"
export GIT_TERMINAL_PROMPT=0
export GH_PROMPT_DISABLED=1
export GH_NO_UPDATE_NOTIFIER=1
export TF_IN_AUTOMATION=1

REPO="$(cd "$(dirname "$0")/.." && pwd)"
STATE="$HOME/.deployed-commit"
BRANCH="main"
cd "$REPO"

log() {
  echo "$(date '+%Y-%m-%d %H:%M:%S') $*"
}

trap 'log "FAILED. Nothing was recorded, so the next run tries again."' ERR

exec 9>"$HOME/.deploy.lock"
if ! flock -n 9; then
  log "another deploy is running, skipping"
  exit 0
fi

if ! git fetch --quiet origin "$BRANCH"; then
  log "WAITING: could not reach GitHub"
  exit 0
fi

NEW="$(git rev-parse "origin/$BRANCH")"
OLD="$(cat "$STATE" 2>/dev/null || true)"

if [ "$NEW" = "$OLD" ]; then
  log "up to date at ${NEW:0:7}"
  exit 0
fi

log "new commit ${NEW:0:7} on origin/$BRANCH"

if [ "$(git branch --show-current)" != "$BRANCH" ]; then
  log "SKIPPED: not on branch $BRANCH"
  exit 0
fi

if ! git diff --quiet || ! git diff --cached --quiet; then
  log "SKIPPED: tracked files have uncommitted changes"
  exit 0
fi

if [ -n "$(git status --porcelain --untracked-files=no)" ]; then
  log "SKIPPED: tracked working tree is not clean"
  exit 0
fi

if ! git merge-base --is-ancestor HEAD "origin/$BRANCH"; then
  log "SKIPPED: local branch has commits not on origin/$BRANCH"
  exit 0
fi


RUN_ID="$(gh run list --repo "$(gh repo view --json nameWithOwner -q .nameWithOwner)" \
  --workflow deploy-gate.yml --branch "$BRANCH" --limit 20 \
  --json databaseId,headSha,status,conclusion \
  --jq "[.[] | select(.headSha == \"$NEW\")][0].databaseId // empty")"

if [ -z "$RUN_ID" ]; then
  log "WAITING: no deploy gate run found for this commit"
  exit 0
fi

RUN_JSON="$(gh run view "$RUN_ID" --repo "$(gh repo view --json nameWithOwner -q .nameWithOwner)" \
  --json status,conclusion)"

STATUS="$(printf '%s' "$RUN_JSON" | jq -r .status)"
CONCLUSION="$(printf '%s' "$RUN_JSON" | jq -r '.conclusion // ""')"

if [ "$STATUS" != "completed" ]; then
  log "WAITING: deploy gate is $STATUS"
  exit 0
fi

if [ "$CONCLUSION" != "success" ]; then
  log "BLOCKED: the gate finished as $CONCLUSION"
  exit 0
fi

git merge --ff-only "origin/$BRANCH"

log "planning OpenTofu configuration"
(
  cd week-5

  tofu init -input=false

  umask 077
  PLAN_FILE="$HOME/.inet-week5.tfplan"
  rm -f "$PLAN_FILE"

  tofu plan -input=false -out="$PLAN_FILE"

  log "reviewing saved OpenTofu plan"
  tofu show -no-color "$PLAN_FILE"

  DESTRUCTIVE_COUNT="$(tofu show -json "$PLAN_FILE" | python3 -c '
import json, sys
plan = json.load(sys.stdin)
changes = plan.get("resource_changes", [])
print(sum(
    1 for item in changes
    if "delete" in item.get("change", {}).get("actions", [])
))
')"

  if [ "$DESTRUCTIVE_COUNT" -gt 0 ]; then
    log "BLOCKED: plan contains $DESTRUCTIVE_COUNT resource deletion or replacement action(s)"
    rm -f "$PLAN_FILE"
    exit 1
  fi

  read -r -p "No destructive changes detected. Type yes to approve this plan: " APPROVAL

  if [ "$APPROVAL" != "yes" ]; then
    log "BLOCKED: manual approval was not provided"
    rm -f "$PLAN_FILE"
    exit 1
  fi

  tofu apply -input=false "$PLAN_FILE"
  rm -f "$PLAN_FILE"
)

log "applying Prometheus configuration"
helm upgrade --install prometheus prometheus-community/prometheus \
  --namespace monitoring \
  --values week-6/prometheus-values.yaml \
  --wait --rollback-on-failure

printf '%s\n' "$NEW" > "$STATE"
log "deployed ${NEW:0:7}"
