#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)"
ENV_FILE="$ROOT_DIR/.env"

if [[ ! -f "$ENV_FILE" ]]; then
  echo "Missing $ENV_FILE"
  exit 1
fi

set -a
source "$ENV_FILE"
set +a

if ! command -v docker >/dev/null 2>&1; then
  echo 'Docker is not installed.'
  exit 1
fi

TIMESTAMP="$(date '+%F_%H%M%S')"
BACKUP_DIR="${GITLAB_CONFIG_DIR}/backups-manual"
mkdir -p "$BACKUP_DIR"

docker exec "$GITLAB_CONTAINER_NAME" gitlab-backup create

tar -czf "$BACKUP_DIR/gitlab-config-${TIMESTAMP}.tar.gz" -C "$GITLAB_CONFIG_DIR" .

echo "Backup completed."
echo "GitLab built-in backup: check ${GITLAB_CONFIG_DIR}/backups or inside mounted backup path configured by GitLab"
echo "Config archive: $BACKUP_DIR/gitlab-config-${TIMESTAMP}.tar.gz"
