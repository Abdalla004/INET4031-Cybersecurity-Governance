#!/usr/bin/env bash

set -Eeuo pipefail

export PATH="/usr/local/bin:/usr/bin:/bin:$PATH"
export KUBECONFIG="${KUBECONFIG:-$HOME/.kube/config}"

BACKUP_DIR="$HOME/backups"
KEEP=12
TIMESTAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP="$BACKUP_DIR/db-$TIMESTAMP.dump"
TEMP="$BACKUP.tmp"

mkdir -p "$BACKUP_DIR"
chmod 700 "$BACKUP_DIR"
umask 077

cleanup() {
    rm -f "$TEMP"
}
trap cleanup EXIT

# Make sure the database contains at least one user table.
TABLE_COUNT="$(kubectl exec deploy/db -- sh -c \
    'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -tAc "SELECT count(*) FROM pg_stat_user_tables"')"

if [ "$TABLE_COUNT" -eq 0 ]; then
    echo "ERROR: No user tables found. Backup cancelled."
    exit 1
fi

echo "Creating backup: $BACKUP"

kubectl exec deploy/db -- sh -c \
    'pg_dump -U "$POSTGRES_USER" -d "$POSTGRES_DB" -Fc' > "$TEMP"

if [ ! -s "$TEMP" ]; then
    echo "ERROR: Backup file is empty."
    exit 1
fi

# Validate the backup archive using pg_restore inside the database pod.
kubectl exec -i deploy/db -- pg_restore --list < "$TEMP" >/dev/null

mv "$TEMP" "$BACKUP"
chmod 600 "$BACKUP"

echo "Backup successful: $BACKUP"
ls -lh "$BACKUP"

# Keep only the 12 newest backups.
find "$BACKUP_DIR" -maxdepth 1 -type f -name 'db-*.dump' \
    -printf '%T@ %p\n' |
    sort -rn |
    awk "NR > $KEEP {print \$2}" |
    while IFS= read -r old_backup; do
        rm -f -- "$old_backup"
    done
