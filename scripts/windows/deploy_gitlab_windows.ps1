param(
  [string]$ProjectRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path,
  [string]$EnvTemplate = '.env.example',
  [switch]$CopyEnvOnly
)

$ErrorActionPreference = 'Stop'

function Ensure-Docker {
  if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    throw '未检测到 docker 命令。请先启动 Docker Desktop，并确认 WSL2 后端可用。'
  }
}

function Ensure-EnvFile {
  $envPath = Join-Path $ProjectRoot '.env'
  $envExamplePath = Join-Path $ProjectRoot $EnvTemplate

  if (-not (Test-Path $envPath)) {
    Copy-Item $envExamplePath $envPath
    Write-Host "已创建 $envPath，请先修改其中的 GITLAB_DOMAIN、GITLAB_EXTERNAL_URL、GITLAB_SSH_PORT。"
    if ($CopyEnvOnly) {
      return $false
    }
    throw '请先编辑 .env 后重新运行脚本。'
  }

  return $true
}

function Start-GitLab {
  Set-Location $ProjectRoot
  docker compose --env-file .env -f docker-compose.yml pull
  docker compose --env-file .env -f docker-compose.yml up -d
}

Ensure-Docker
$envReady = Ensure-EnvFile
if (-not $envReady) {
  exit 0
}
Start-GitLab

Write-Host ''
Write-Host 'GitLab 已开始部署。常用命令：'
Write-Host '  docker compose --env-file .env -f docker-compose.yml ps'
Write-Host '  docker logs -f gitlab-ce'
Write-Host '  docker exec -it gitlab-ce grep "Password:" /etc/gitlab/initial_root_password'
