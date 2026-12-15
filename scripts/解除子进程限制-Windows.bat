@echo off
chcp 936 >nul
title iDroid -解除安卓子进程限制 (魅族21 Pro)
set "ADB=%~dp0platform-tools\adb.exe"
if not exist "%ADB%" set "ADB=E:/龙虾测试/platform-tools/adb.exe"

echo ============================================
echo   iDroid 子进程限制解除工具
echo   目标: 魅族 21 Pro / 需要已开 USB 调试并连数据线
echo ============================================
echo.

echo [1/5] 检测 ADB 设备连接...
"%ADB%" devices
echo.
echo 如果没有看到设备序列号,请先:
echo   1) 手机: 设置-关于手机-连续点"版本号"7次 开启开发者选项
echo   2) 手机: 开发者选项里打开 "USB调试"
echo   3) USB数据线连接电脑,手机弹窗点"允许"
echo   4) 本窗口关掉,重新双击本脚本
echo.
pause

echo [2/5] 关闭 phantom 进程监控...
"%ADB%" shell settings put global settings_enable_monitor_phantom_procs false

echo [3/5] 允许 device_config 测试修改...
"%ADB%" shell device_config set_sync_disabled_for_tests persistent

echo [4/5] 把子进程上限提到最大...
"%ADB%" shell device_config put activity_manager max_phantom_processes 2147483647

echo [5/5] 验证结果...
echo --- phantom 监控开关 (期望 false) ---
"%ADB%" shell settings get global settings_enable_monitor_phantom_procs
echo --- 子进程上限 (期望 2147483647) ---
"%ADB%" shell dumpsys activity settings | findstr max_phantom_processes
echo.
echo ============================================
echo   完成! 两项目标值应为 false 和 2147483647
echo   然后回到手机,重新打开 iDroid 启动即可
echo ============================================
echo.
pause
