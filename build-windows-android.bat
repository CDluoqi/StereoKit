@echo off
REM =========================
REM 1. 参数设置（可手动修改）
REM =========================
set BRANCH=main
set MAJOR=1
set MINOR=0
set PATCH=0
set PRE=0
set PRENAME=preview

REM =========================
REM 2. 检出代码（假设已在本地）
REM =========================
REM git checkout %BRANCH%

REM =========================
REM 3. 设置版本号
REM =========================
powershell -ExecutionPolicy Bypass -File tools\Set-Version.ps1 -major %MAJOR% -minor %MINOR% -patch %PATCH% -pre %PRE% -preName %PRENAME%
if %errorlevel% neq 0 (
    echo Set-Version.ps1 执行失败
    exit /b 1
)

REM =========================
REM 4. 构建 Windows 各平台
REM =========================
echo 构建 Win32 x64
cmake --preset Win32_x64_Release
cmake --build --preset Win32_x64_Release
if %errorlevel% neq 0 exit /b 1

echo 构建 Win32 Arm64
cmake --preset Win32_Arm64_Release
cmake --build --preset Win32_Arm64_Release
if %errorlevel% neq 0 exit /b 1

echo 构建 UWP x64
cmake --preset Uwp_x64_Release
cmake --build --preset Uwp_x64_Release
if %errorlevel% neq 0 exit /b 1

echo 构建 UWP ARM64
cmake --preset Uwp_Arm64_Release
cmake --build --preset Uwp_Arm64_Release
if %errorlevel% neq 0 exit /b 1

echo 构建 UWP ARM32
cmake --preset Uwp_Arm32_Release
cmake --build --preset Uwp_Arm32_Release
if %errorlevel% neq 0 exit /b 1

REM =========================
REM 5. 构建 Android 各平台
REM =========================
REM 需要提前配置好 ANDROID_NDK_HOME 环境变量

if "%ANDROID_NDK_HOME%"=="" (
    echo 请先设置 ANDROID_NDK_HOME 环境变量，指向你的 Android NDK 路径
    exit /b 1
)

set NDK=%ANDROID_NDK_HOME%

echo 构建 Android ARM64
cmake --preset Android_Arm64_Release -DNDK=%NDK%
cmake --build --preset Android_Arm64_Release
if %errorlevel% neq 0 exit /b 1

echo 构建 Android x64
cmake --preset Android_x64_Release -DNDK=%NDK%
cmake --build --preset Android_x64_Release
if %errorlevel% neq 0 exit /b 1

REM =========================
REM 6. 打包（可选）
REM =========================
REM powershell -ExecutionPolicy Bypass -File tools\Build-Nuget.ps1 -nobuild -notest

REM =========================
REM 7. 上传/提交（本地可省略）
REM =========================
REM git add --all
REM git commit -m "v%MAJOR%.%MINOR%.%PATCH%"
REM git tag -a v%MAJOR%.%MINOR%.%PATCH% -m "v%MAJOR%.%MINOR%.%PATCH%"
REM git push
REM git push origin v%MAJOR%.%MINOR%.%PATCH%

echo 构建完成！
pause 