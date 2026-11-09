#!/usr/bin/env bash

set -Eeuo pipefail

export PATH="/usr/local/bin:/usr/bin:/bin:$PATH"
export KUBECONFIG="${KUBECONFIG:-$HOME/.kube/config}"

if [ "$#" -ne 1 ]; then
    echo "Usage: $0 /path/to/backup.dump" >&2
    exit 2
fi

BACKUP="$1"

if [ ! -f "$BACKUP" ] || [ ! -s "$BACKUP" ]; then
    echo "ERROR: Backup file does not exist or is empty."
    exit 1
fi

echo "Validating backup..."

kubectl exec -i deploy/db -- pg_restore --list < "$BACKUP" >/dev/null

echo "Restoring database from: $BACKUP"

kubectl exec -i deploy/db -- sh -c \
    'pg_restore -U "$POSTGRES_USER" -d "$POSTGRES_DB" --clean --if-exists --no-owner --no-acl' \
    < "$BACKUP"

echo "Restore completed."
