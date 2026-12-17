@echo off
chcp 65001 >nul
title NUEDC PrintMotion AI — 一键安装器
echo 正在启动 NUEDC PrintMotion AI 一键安装...
echo （推荐右键本文件「以管理员身份运行」，可自动写入 SolidWorks 全机插件列表）
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1" %*
echo.
pause
