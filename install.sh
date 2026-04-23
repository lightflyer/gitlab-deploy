#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd -- "$SCRIPT_DIR" && pwd)"
ENV_FILE="$ROOT_DIR/.env"

if [[ ${EUID} -ne 0 ]]; then
  echo 'Please run as root: sudo bash install.sh'
  exit 1
fi

cd "$ROOT_DIR"

if [[ ! -f "$ENV_FILE" ]]; then
  cp .env.example .env
  echo 'Created .env from .env.example. Please edit it before re-running install.sh.'
  exit 1
fi

bash scripts/prepare_host.sh
bash scripts/deploy_gitlab.sh

echo
echo 'Install flow completed. GitLab may still be initializing for several minutes.'
echo 'Next steps:'
echo '  1) docker compose --env-file .env -f docker-compose.yml ps'
echo '  2) docker logs -f gitlab-ce'
echo '  3) docker exec -it gitlab-ce grep "Password:" /etc/gitlab/initial_root_password'
