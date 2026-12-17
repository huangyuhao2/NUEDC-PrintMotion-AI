<#
.SYNOPSIS
  NUEDC PrintMotion AI — 一键安装脚本 (SolidWorks + DfAM 3D打印 AI 运动机构设计插件)
.DESCRIPTION
  下载 GitHub Release 压缩包解压后，只需运行这一条命令即可完成全部环境配置与插件注册：
    powershell -ExecutionPolicy Bypass -File .\install.ps1
  支持：
    - 自动探测本机 SolidWorks (2020-2026)
    - 自动安装 uv + Python 3.12 独立虚拟环境与 build123d / OpenCASCADE / fcl / trimesh 物理校验引擎（默认开启清华镜像加速）
    - 直接注册预编译好的 SolidWorks 64位 COM 插件（无需安装 Visual Studio！）
    - 管理员权限注册到全机 HKLM（推荐，SolidWorks 插件列表自动可见）；无管理员权限自动降级注册 HKCU
#>
param(
    [switch]$OfficialPyPI,
    [switch]$BuildFromSource,
    [switch]$PerUserOnly,
    [switch]$SkipVerify
)

$ErrorActionPreference = "Stop"
$RootDir = $PSScriptRoot
$EngineDir = Join-Path $RootDir "ai-engine"
$Guid = "{A9E4D2C1-7B3F-4E58-9A12-3D6F8C4E2B10}"
$Title = "NUEDC PrintMotion AI (电赛3D打印机构)"
$Desc  = "面向全国大学生电子设计竞赛与快速 3D 打印的 SolidWorks AI 运动机构设计插件 (DfAM-First)"
$ClassName = "SwPrintMotionAddIn.AddIn"

function Step($n, $msg) {
    Write-Host "`n[$n/5] $msg" -ForegroundColor Cyan
}

Write-Host "============================================================" -ForegroundColor Blue
Write-Host "  NUEDC PrintMotion AI — 电赛极速 3D 打印机构插件一键安装" -ForegroundColor White
Write-Host "============================================================" -ForegroundColor Blue

# ------------------------------------------------------------------ 1. Check SolidWorks & Privileges
Step 1 "检查系统环境与 SolidWorks 安装状态..."
if (-not [Environment]::Is64BitOperatingSystem) {
    throw "仅支持 64 位 Windows 系统。"
}
$IsAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
Write-Host "  管理员权限 : $IsAdmin"

$swRunning = Get-Process SLDWORKS -ErrorAction SilentlyContinue
if ($swRunning) {
    Write-Host "  [提示] 检测到 SolidWorks 正在运行，请先保存文档并关闭 SolidWorks 后再继续，以免 DLL 被占用。" -ForegroundColor Yellow
}

$swFound = @()
foreach ($regPath in @("HKLM:\SOFTWARE\SolidWorks", "HKLM:\SOFTWARE\SolidWorks\Applications\PDMWorks Enterprise")) {
    if (Test-Path $regPath) {
        Get-ChildItem $regPath -ErrorAction SilentlyContinue | ForEach-Object {
            if ($_.PSChildName -match "SOLIDWORKS \d{4}") { $swFound += $_.PSChildName }
        }
    }
}
if ($swFound.Count -gt 0) {
    Write-Host "  已检测到   : $($swFound -join ', ')" -ForegroundColor Green
} else {
    Write-Host "  [提示] 未在注册表探测到 SolidWorks 版本名（若自定义路径安装请忽略，插件仍会正常注册）。" -ForegroundColor Yellow
}

# ------------------------------------------------------------------ 2. Locate or install uv
Step 2 "配置 Python 3.12 与物理校验引擎 (build123d / OpenCASCADE / fcl / trimesh)..."
$uvCmd = Get-Command uv -ErrorAction SilentlyContinue
if (-not $uvCmd) {
    $candPaths = @(
        (Join-Path $env:USERPROFILE ".local\bin\uv.exe"),
        (Join-Path $env:USERPROFILE ".cargo\bin\uv.exe"),
        (Join-Path $env:LOCALAPPDATA "Microsoft\WinGet\Links\uv.exe")
    )
    foreach ($cp in $candPaths) {
        if (Test-Path $cp) { $uvCmd = Get-Item $cp; break }
    }
}
if (-not $uvCmd) {
    Write-Host "  未检测到 uv，正在自动安装轻量级 Python 环境管理器 uv..." -ForegroundColor Yellow
    try {
        Invoke-RestMethod "https://astral.sh/uv/install.ps1" | Invoke-Expression
    } catch {
        Write-Host "  官方脚本下载受限，尝试使用 pip 安装 uv..." -ForegroundColor Yellow
        python -m pip install -U uv -i https://pypi.tuna.tsinghua.edu.cn/simple
    }
    $env:PATH = "$env:USERPROFILE\.local\bin;$env:USERPROFILE\.cargo\bin;$env:PATH"
    $uvCmd = Get-Command uv -ErrorAction SilentlyContinue
}
if (-not $uvCmd) {
    throw "未能自动安装 uv，请手动安装 Python 3.12 与 uv (pip install uv) 后重试。"
}
$uvExe = if ($uvCmd -is [System.IO.FileInfo]) { $uvCmd.FullName } else { $uvCmd.Source }
Write-Host "  使用 uv    : $uvExe"

Push-Location $EngineDir
try {
    if (-not $OfficialPyPI) {
        $env:UV_DEFAULT_INDEX = "https://pypi.tuna.tsinghua.edu.cn/simple"
        Write-Host "  下载加速   : 清华 PyPI 镜像（加 -OfficialPyPI 可切回官方源）" -ForegroundColor Green
    }
    & $uvExe sync --python 3.12
    if ($LASTEXITCODE -ne 0) {
        Write-Host "  镜像同步失败，自动回退官方 PyPI 重试..." -ForegroundColor Yellow
        Remove-Item Env:UV_DEFAULT_INDEX -ErrorAction SilentlyContinue
        & $uvExe sync --python 3.12
        if ($LASTEXITCODE -ne 0) { throw "Python 依赖安装失败 (exit $LASTEXITCODE)" }
    }
} finally {
    Pop-Location
}

# ------------------------------------------------------------------ 3. Locate or build SolidWorks Add-In DLL
Step 3 "准备 SolidWorks 64位原生插件 DLL..."
$prebuiltDll = Join-Path $RootDir "sw-addin-bin\SwPrintMotionAddIn.dll"
$devDll      = Join-Path $RootDir "sw-addin\bin\x64\Release\net48\SwPrintMotionAddIn.dll"
$DllPath     = $null

if (-not $BuildFromSource -and (Test-Path $prebuiltDll)) {
    $DllPath = (Resolve-Path $prebuiltDll).Path
    Write-Host "  使用预编译插件（免装 Visual Studio）: $DllPath" -ForegroundColor Green
} elseif (-not $BuildFromSource -and (Test-Path $devDll)) {
    $DllPath = (Resolve-Path $devDll).Path
    Write-Host "  使用已编译插件: $DllPath" -ForegroundColor Green
} else {
    $buildScript = Join-Path $RootDir "sw-addin\Scripts\build.ps1"
    if (-not (Test-Path $buildScript)) {
        throw "未找到预编译 DLL (sw-addin-bin\SwPrintMotionAddIn.dll) 且未找到源码编译脚本。"
    }
    Write-Host "  正在从源码编译 SwPrintMotionAddIn.csproj..." -ForegroundColor Yellow
    & $buildScript
    if ($LASTEXITCODE -ne 0) { throw "插件编译失败" }
    $DllPath = (Resolve-Path $devDll).Path
}

# ------------------------------------------------------------------ 4. Register COM & SolidWorks Add-In
Step 4 "注册 SolidWorks 64位 COM 插件..."
$CodeBase = ([Uri]$DllPath).AbsoluteUri
$AsmName  = [Reflection.AssemblyName]::GetAssemblyName($DllPath).FullName

if ($IsAdmin -and -not $PerUserOnly) {
    $regasm = "C:\Windows\Microsoft.NET\Framework64\v4.0.30319\RegAsm.exe"
    if (-not (Test-Path $regasm)) { throw "未找到 .NET Framework 4.8 64位 RegAsm.exe ($regasm)" }
    & $regasm /codebase $DllPath | Out-Host
    if ($LASTEXITCODE -ne 0) { throw "RegAsm 注册失败 (exit $LASTEXITCODE)" }

    $swKey = "HKLM:\SOFTWARE\SolidWorks\AddIns\$Guid"
    New-Item -Path $swKey -Force | Out-Null
    Set-ItemProperty -Path $swKey -Name "(Default)" -Value 1
    Set-ItemProperty -Path $swKey -Name "Title" -Value $Title
    Set-ItemProperty -Path $swKey -Name "Description" -Value $Desc

    $startKey = "HKCU:\SOFTWARE\SolidWorks\AddInsStartup\$Guid"
    New-Item -Path $startKey -Force | Out-Null
    Set-ItemProperty -Path $startKey -Name "(Default)" -Value 1
    Write-Host "  已完成全机 (HKLM) 注册，SolidWorks 启动时将自动加载插件！" -ForegroundColor Green
} else {
    $clsidKey  = "HKCU:\Software\Classes\CLSID\$Guid"
    $inprocKey = "$clsidKey\InprocServer32"
    New-Item -Path $inprocKey -Force | Out-Null
    Set-ItemProperty -Path $clsidKey  -Name "(Default)" -Value $ClassName
    Set-ItemProperty -Path $inprocKey -Name "(Default)" -Value "mscoree.dll"
    Set-ItemProperty -Path $inprocKey -Name "ThreadingModel" -Value "Both"
    Set-ItemProperty -Path $inprocKey -Name "Class" -Value $ClassName
    Set-ItemProperty -Path $inprocKey -Name "Assembly" -Value $AsmName
    Set-ItemProperty -Path $inprocKey -Name "RuntimeVersion" -Value "v4.0.30319"
    Set-ItemProperty -Path $inprocKey -Name "CodeBase" -Value $CodeBase

    $progIdKey = "HKCU:\Software\Classes\$ClassName\CLSID"
    New-Item -Path $progIdKey -Force | Out-Null
    Set-ItemProperty -Path $progIdKey -Name "(Default)" -Value $Guid

    $swKey = "HKCU:\SOFTWARE\SolidWorks\AddIns\$Guid"
    New-Item -Path $swKey -Force | Out-Null
    Set-ItemProperty -Path $swKey -Name "(Default)" -Value 1
    Set-ItemProperty -Path $swKey -Name "Title" -Value $Title
    Set-ItemProperty -Path $swKey -Name "Description" -Value $Desc

    $startKey = "HKCU:\SOFTWARE\SolidWorks\AddInsStartup\$Guid"
    New-Item -Path $startKey -Force | Out-Null
    Set-ItemProperty -Path $startKey -Name "(Default)" -Value 1

    Write-Host "  已完成当前用户 (HKCU) 注册。" -ForegroundColor Yellow
    Write-Host "  [建议] 若打开 SolidWorks 后「工具 -> 插件」未显示，请右键「以管理员身份运行」install.bat 重新注册到 HKLM。" -ForegroundColor Yellow
}

# ------------------------------------------------------------------ 5. Verify Python CAD / Physics Engine
Step 5 "校验本地 CAD 几何与碰撞引擎完整性..."
if (-not $SkipVerify) {
    $pyExe = Join-Path $EngineDir ".venv\Scripts\python.exe"
    & $pyExe -c "import build123d, trimesh, fcl, fastapi, fitz, docx; print('  引擎自检通过: build123d + trimesh + python-fcl + FastAPI + PDF/Word 解析均已就绪 ✓')"
    if ($LASTEXITCODE -ne 0) { throw "Python 引擎依赖自检失败" }
}

Write-Host "`n============================================================" -ForegroundColor Green
Write-Host "  安装完成！请打开 SolidWorks 使用 NUEDC PrintMotion AI" -ForegroundColor Green
Write-Host "============================================================" -ForegroundColor Green
Write-Host "使用步骤："
Write-Host "  1. 打开 SolidWorks -> 点击右侧任务窗格中的「PrintMotion AI」图标（首次启动会自动拉起本地 AI 引擎）"
Write-Host "  2. 点击右上角「API / URL」，选择你常用的模型（Gemini 4 / DeepSeek V4 / GPT-6 / Claude 5 / 通义千问 4 / GLM-5 / Kimi 等）填写 API Key 并点击保存"
Write-Host "  3. 直接拖入电赛题目 PDF/Word 或输入机构需求 -> 解析 -> 确认生成 -> 一键导入装配体 -> 导出单盘 3MF 切片打印！"
Write-Host ""
