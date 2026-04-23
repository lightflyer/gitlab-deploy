param(
  [string]$DockerPackageId = 'Docker.DockerDesktop'
)

$ErrorActionPreference = 'Stop'

function Require-Admin {
  $currentIdentity = [Security.Principal.WindowsIdentity]::GetCurrent()
  $principal = New-Object Security.Principal.WindowsPrincipal($currentIdentity)
  if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw '请使用管理员权限运行 PowerShell。'
  }
}

function Ensure-Winget {
  if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    throw '未检测到 winget，请先安装 App Installer 后重试。'
  }
}

function Enable-RequiredFeatures {
  Write-Host '启用 WSL 和虚拟机平台功能...'
  dism.exe /online /enable-feature /featurename:Microsoft-Windows-Subsystem-Linux /all /norestart | Out-Host
  dism.exe /online /enable-feature /featurename:VirtualMachinePlatform /all /norestart | Out-Host
}

function Ensure-WSL2Default {
  Write-Host '设置 WSL 默认版本为 2...'
  wsl --set-default-version 2 | Out-Host
}

function Install-DockerDesktop {
  Write-Host '通过 winget 安装 Docker Desktop...'
  winget install --id $DockerPackageId --exact --accept-source-agreements --accept-package-agreements --silent
}

function Open-DockerDesktop {
  $dockerDesktopExe = "$Env:ProgramFiles\Docker\Docker\Docker Desktop.exe"
  if (Test-Path $dockerDesktopExe) {
    Write-Host '启动 Docker Desktop...'
    Start-Process -FilePath $dockerDesktopExe
  } else {
    Write-Warning '未找到 Docker Desktop 可执行文件，请手动启动一次 Docker Desktop 完成初始化。'
  }
}

Require-Admin
Ensure-Winget
Enable-RequiredFeatures
Ensure-WSL2Default
Install-DockerDesktop
Open-DockerDesktop

Write-Host ''
Write-Host 'Windows 侧依赖安装已完成。'
Write-Host '如果系统提示重启，请先重启电脑，再重新打开 Docker Desktop。'
Write-Host 'Docker Desktop 首次启动后，请确认 Settings -> General 中启用了 Use the WSL 2 based engine。'
