@echo off
chcp 65001 >nul 2>&1
cd /d "%~dp0"

echo ================================
echo   视频转 GIF 工具 (Windows)
echo ================================
echo.

:: ========== 检测 Python ==========
where python >nul 2>&1
if %errorlevel% equ 0 (
    echo [OK] 已找到 Python
    goto :check_ffmpeg
)

echo [!!] 未找到 Python，正在尝试自动安装...
echo     使用 winget 安装 Python 3.13 ...
winget install Python.Python.3.13 --accept-source-agreements --accept-package-agreements
if %errorlevel% neq 0 (
    echo.
    echo [错误] 自动安装 Python 失败，请手动安装：
    echo     下载地址: https://www.python.org/downloads/
    echo     安装时请勾选 "Add Python to PATH"
    echo.
    pause
    exit /b 1
)

:: 刷新环境变量（需要重启 cmd 才能生效）
echo.
echo [提示] Python 安装完成！但需要重新打开此脚本才能生效。
echo        请关闭本窗口，然后重新双击「启动.bat」。
echo.
pause
exit /b 0

:check_ffmpeg
:: ========== 检测 ffmpeg ==========
where ffmpeg >nul 2>&1
if %errorlevel% equ 0 (
    echo [OK] 已找到 ffmpeg
    goto :check_flask
)

echo [!!] 未找到 ffmpeg，正在尝试自动安装...
echo     使用 winget 安装 ffmpeg ...
winget install Gyan.FFmpeg --accept-source-agreements --accept-package-agreements
if %errorlevel% neq 0 (
    echo.
    echo [错误] 自动安装 ffmpeg 失败，请手动安装：
    echo     下载地址: https://www.gyan.dev/ffmpeg/builds/
    echo     下载 ffmpeg-release-essentials.zip，解压后将 bin 目录添加到系统 PATH
    echo.
    pause
    exit /b 1
)

:: 检查安装后是否可用
where ffmpeg >nul 2>&1
if %errorlevel% neq 0 (
    echo.
    echo [提示] ffmpeg 安装完成！但需要重新打开此脚本才能生效。
    echo        请关闭本窗口，然后重新双击「启动.bat」。
    echo.
    pause
    exit /b 0
)
echo [OK] ffmpeg 安装成功

:check_flask
:: ========== 检测 Flask ==========
python -c "import flask" >nul 2>&1
if %errorlevel% equ 0 (
    echo [OK] 已找到 Flask
    goto :start_server
)

echo [!!] 未找到 Flask，正在自动安装...
pip install flask
if %errorlevel% neq 0 (
    echo.
    echo [错误] Flask 安装失败，请手动执行：
    echo     pip install flask
    echo.
    pause
    exit /b 1
)

:: 再次检测
python -c "import flask" >nul 2>&1
if %errorlevel% neq 0 (
    echo [错误] Flask 安装后仍无法导入，请检查 Python 和 pip 配置。
    pause
    exit /b 1
)
echo [OK] Flask 安装成功

:start_server
:: ========== 创建目录 ==========
if not exist uploads mkdir uploads
if not exist output mkdir output

echo.
echo 正在启动服务器 http://127.0.0.1:5050 ...
echo 浏览器将自动打开，如未打开请手动访问上述地址。
echo.
echo 关闭本窗口即可停止服务。
echo.

:: 延迟后打开浏览器
start "" http://127.0.0.1:5050

:: 前台运行 Python 服务（关闭窗口即停止）
python server.py
