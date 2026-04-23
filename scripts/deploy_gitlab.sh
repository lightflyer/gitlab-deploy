#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)"
ENV_FILE="$ROOT_DIR/.env"
COMPOSE_FILE="$ROOT_DIR/docker-compose.yml"

if [[ ! -f "$ENV_FILE" ]]; then
  echo "Missing $ENV_FILE"
  echo 'Copy .env.example to .env and edit it first.'
  exit 1
fi

set -a
source "$ENV_FILE"
set +a

if ! command -v docker >/dev/null 2>&1; then
  echo 'Docker is not installed. Run scripts/prepare_host.sh first.'
  exit 1
fi

mkdir -p "$GITLAB_CONFIG_DIR" "$GITLAB_LOGS_DIR" "$GITLAB_DATA_DIR"

cd "$ROOT_DIR"
docker compose --env-file "$ENV_FILE" -f "$COMPOSE_FILE" pull
docker compose --env-file "$ENV_FILE" -f "$COMPOSE_FILE" up -d

echo
echo 'GitLab deployment started.'
echo 'Useful commands:'
echo "  docker compose --env-file $ENV_FILE -f $COMPOSE_FILE ps"
echo "  docker logs -f $GITLAB_CONTAINER_NAME"
echo
echo 'Open the URL after initialization completes:'
echo "  $GITLAB_EXTERNAL_URL"
echo
echo 'To get the initial root password:'
echo "  docker exec -it $GITLAB_CONTAINER_NAME grep 'Password:' /etc/gitlab/initial_root_password"
