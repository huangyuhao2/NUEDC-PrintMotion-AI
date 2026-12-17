@echo off
chcp 65001 >nul
title NUEDC PrintMotion AI 本地引擎 (127.0.0.1:18765)
cd /d "%~dp0ai-engine"
if exist ".venv\Scripts\python.exe" (
    ".venv\Scripts\python.exe" server.py
) else (
    echo [错误] 尚未运行安装脚本，请先运行根目录的 install.bat 或 install.ps1
    pause
)
