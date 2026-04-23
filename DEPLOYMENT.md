# GitLab 部署步骤

本文档保留两套方案：
- Linux 主机部署
- Windows 主机部署

两套方案共用：
- `docker-compose.yml`
- `.env`
- GitLab 容器镜像

## 一、通用准备

部署前至少确认这些：
- 目标机器资源不低于 `2C4G`
- 计划开放端口：`80`、`443`、`2222`
- 目标机器磁盘空间足够
- 局域网或目标网络可访问这台机器

首次修改配置时：

```bash
cp .env.example .env
```

至少修改：
- `GITLAB_DOMAIN`
- `GITLAB_EXTERNAL_URL`
- `GITLAB_SSH_PORT`

如果用局域网 IP：

```env
GITLAB_DOMAIN=192.168.1.100
GITLAB_EXTERNAL_URL=http://192.168.1.100
GITLAB_SSH_PORT=2222
```

---

## 二、Linux 主机部署

适用：
- Ubuntu 20.04
- Ubuntu 22.04
- 远程 Linux 服务器
- 本地 Linux 主机

### 1. 放置项目目录

例如：

```bash
sudo mkdir -p /opt/gitlab-deploy
sudo cp -r ./gitlab-deploy/* /opt/gitlab-deploy/
cd /opt/gitlab-deploy
```

### 2. 准备环境变量

```bash
cp .env.example .env
vim .env
```

### 3. 安装 Docker

```bash
chmod +x scripts/*.sh
sudo bash scripts/prepare_host.sh
```

这个脚本会：
- 安装 Docker
- 安装 Docker Compose 插件
- 启动 Docker 服务

### 4. 启动 GitLab

```bash
sudo bash scripts/deploy_gitlab.sh
```

### 5. 查看状态

```bash
docker compose --env-file .env -f docker-compose.yml ps
docker logs -f gitlab-ce
```

### 6. 获取初始密码

```bash
docker exec -it gitlab-ce grep 'Password:' /etc/gitlab/initial_root_password
```

### 7. 访问地址

```text
http://你的域名或IP
```

SSH clone 示例：

```bash
git clone ssh://git@your-domain-or-ip:2222/group/project.git
```

---

## 三、Windows 主机部署

适用：
- Windows 10/11
- Docker Desktop
- WSL2 后端
- 局域网内使用 GitLab

### 1. 拉取项目

把项目放到一个本地目录，例如：

```text
D:\gitlab-deploy
```

也可以直接 `git clone` 到该目录。

### 2. 安装 Docker Desktop

以管理员身份运行：

```text
install-docker-desktop.bat
```

它会尝试自动完成这些事：
- 启用 `WSL`
- 启用 `VirtualMachinePlatform`
- 设置 `WSL2` 为默认版本
- 通过 `winget` 安装 Docker Desktop
- 自动尝试启动 Docker Desktop

注意：
- 该脚本需要管理员权限
- 机器上需要有 `winget`
- 如果系统提示重启，先重启电脑
- 首次打开 Docker Desktop 后，确认启用了 `Use the WSL 2 based engine`

### 3. 修改 `.env`

在项目目录里：

```text
复制 .env.example 为 .env
```

例如局域网部署：

```env
GITLAB_DOMAIN=192.168.1.100
GITLAB_EXTERNAL_URL=http://192.168.1.100
GITLAB_SSH_PORT=2222
GITLAB_HTTP_PORT=80
GITLAB_HTTPS_PORT=443
```

Windows 本地路径建议改成这种形式：

```env
GITLAB_CONFIG_DIR=D:/gitlab-deploy-data/config
GITLAB_LOGS_DIR=D:/gitlab-deploy-data/logs
GITLAB_DATA_DIR=D:/gitlab-deploy-data/data
```

### 4. 启动 GitLab

直接运行：

```text
deploy-gitlab-windows.bat
```

这个脚本会：
- 检查 `docker` 是否可用
- 如果没有 `.env`，自动从 `.env.example` 复制
- 拉取 GitLab 镜像
- 后台启动 GitLab 容器

### 5. 查看状态

在 PowerShell 或终端里执行：

```powershell
docker compose --env-file .env -f docker-compose.yml ps
docker logs -f gitlab-ce
```

### 6. 获取初始密码

```powershell
docker exec -it gitlab-ce grep "Password:" /etc/gitlab/initial_root_password
```

### 7. 局域网访问

浏览器访问：

```text
http://你的Windows局域网IP
```

SSH clone 示例：

```bash
git clone ssh://git@192.168.1.100:2222/group/project.git
```

### 8. Windows 侧注意事项

- Windows 防火墙需要允许 `80`、`443`、`2222`
- Docker Desktop 需要保持运行
- 目标电脑不要自动睡眠
- 第一次启动 GitLab 可能需要 `5~15` 分钟

---

## 四、备份

Linux / Windows 共用：

```bash
bash scripts/backup_gitlab.sh
```

如果在 Windows 中执行，建议在 WSL 或 Git Bash 中运行该脚本。

---

## 五、不建议做的事

- 不要在同机跑 GitLab Runner
- 不要同时跑 Jenkins / Harbor / Nexus / SonarQube
- 不要在这台机器上堆大量构建产物

---

## 六、后续建议

如果后面你要：
- 公网访问
- 稳定 7x24 在线
- 多人频繁使用
- 跑 CI/CD

建议再升级成：
- 更高配置主机
- 独立 Runner
- 或迁移到云服务器
