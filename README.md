# GitLab 单机部署包

这个目录提供一套 GitLab 单机部署材料，同时保留两种部署方式：
- Linux 主机部署
- Windows + Docker Desktop + WSL2 部署

目标：
- 快速搭起一个可访问的 GitLab
- 用于代码仓库、权限、MR、Issue、Wiki
- 暂时不在同机跑重型 CI Runner

## 目录说明

- `README.md`：入口说明
- `DEPLOYMENT.md`：Linux / Windows 完整部署步骤
- `docker-compose.yml`：GitLab CE 单机部署模板
- `scripts/prepare_host.sh`：Linux 宿主机准备脚本
- `scripts/deploy_gitlab.sh`：Linux / WSL 环境下的 GitLab 部署脚本
- `scripts/backup_gitlab.sh`：GitLab 备份脚本
- `scripts/windows/install_docker_desktop.ps1`：Windows 一键安装 Docker Desktop
- `scripts/windows/deploy_gitlab_windows.ps1`：Windows 一键部署 GitLab
- `install-docker-desktop.bat`：Windows 安装 Docker Desktop 入口
- `deploy-gitlab-windows.bat`：Windows 部署 GitLab 入口
- `.env.example`：环境变量示例

## 推荐使用方式

### 方案一：Linux 主机

1. 准备 Ubuntu 22.04 / 20.04
2. 将本目录放到目标机器，例如 `/opt/gitlab-deploy`
3. 修改 `.env`
4. 执行 `scripts/prepare_host.sh`
5. 执行 `scripts/deploy_gitlab.sh`

### 方案二：Windows 主机

1. 将本目录拉到目标 Windows 电脑
2. 右键以管理员身份运行 `install-docker-desktop.bat`
3. 如系统提示，先重启
4. 首次打开 Docker Desktop，确认启用 WSL2 引擎
5. 修改 `.env`
6. 双击 `deploy-gitlab-windows.bat`

## 适用范围

适合：
- 小团队早期试运行
- 代码集中管理
- Merge Request / Issue / Wiki

不建议当前阶段做：
- 同机跑 GitLab Runner
- 同机跑 Jenkins / Harbor / Nexus / SonarQube
- 重型 CI/CD

## 最低建议资源

- 2 vCPU
- 4 GB RAM
- 40 GB 磁盘

更推荐：
- 4 vCPU
- 8 GB RAM
- 100 GB SSD

## 端口建议

- `80`：GitLab Web
- `443`：GitLab HTTPS
- `2222`：GitLab SSH

详细步骤见：`DEPLOYMENT.md`
