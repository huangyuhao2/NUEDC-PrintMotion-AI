<#
.SYNOPSIS
  卸载 NUEDC PrintMotion AI SolidWorks 插件并停止后台 AI 引擎
#>
$ErrorActionPreference = "SilentlyContinue"
$Guid = "{A9E4D2C1-7B3F-4E58-9A12-3D6F8C4E2B10}"
$ClassName = "SwPrintMotionAddIn.AddIn"

Write-Host "正在停止本地 Python AI 引擎 (127.0.0.1:18765)..."
Get-NetTCPConnection -LocalPort 18765 -State Listen | ForEach-Object {
    Stop-Process -Id $_.OwningProcess -Force
}

$IsAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if ($IsAdmin) {
    $regasm = "C:\Windows\Microsoft.NET\Framework64\v4.0.30319\RegAsm.exe"
    foreach ($cand in @(
        (Join-Path $PSScriptRoot "sw-addin-bin\SwPrintMotionAddIn.dll"),
        (Join-Path $PSScriptRoot "sw-addin\bin\x64\Release\net48\SwPrintMotionAddIn.dll")
    )) {
        if (Test-Path $cand) { & $regasm /unregister $cand | Out-Null }
    }
    Remove-Item "HKLM:\SOFTWARE\SolidWorks\AddIns\$Guid" -Recurse -Force
}

Remove-Item "HKCU:\SOFTWARE\SolidWorks\AddIns\$Guid" -Recurse -Force
Remove-Item "HKCU:\SOFTWARE\SolidWorks\AddInsStartup\$Guid" -Recurse -Force
Remove-Item "HKCU:\Software\Classes\CLSID\$Guid" -Recurse -Force
Remove-Item "HKCU:\Software\Classes\$ClassName" -Recurse -Force

Write-Host "卸载完成！如需彻底清理磁盘，可直接删除本文件夹。" -ForegroundColor Green
