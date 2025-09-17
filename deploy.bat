@echo off
:: Windows 部署批处理脚本（适配 Jenkins 工作目录）
set "JENKINS_WORKSPACE=C:\ProgramData\Jenkins\.jenkins\workspace\my-python-webapp"
set "DEPLOY_DIR=D:\my-python-webapp-deploy"  :: Windows 部署目录（避免与源码目录冲突）
set "PORT=5000"                               :: Flask 应用端口
set "PYTHON_PATH="%~dp0\venv\Scripts\python.exe""  :: 虚拟环境 Python 路径（后续创建）
:: 1. 停止当前运行的 Flask 服务（避免端口占用）
echo 正在停止现有 Flask 服务...
taskkill /f /im python.exe /fi "windowtitle eq Flask*" 2>nul
taskkill /f /im python.exe /fi "imagename eq python.exe" /fi "commandline eq *src\app.py*" 2>nul
:: 2. 初始化部署目录
echo 初始化部署目录...
if not exist "%DEPLOY_DIR%" mkdir "%DEPLOY_DIR%"
del /q /s "%DEPLOY_DIR%\*" 2>nul
:: 3. 复制代码到部署目录
echo 复制代码到部署目录...
xcopy "%JENKINS_WORKSPACE%\*" "%DEPLOY_DIR%\" /e /y /q
:: 4. 创建并激活 Python 虚拟环境（避免依赖冲突）
echo 创建 Python 虚拟环境...
cd /d "%DEPLOY_DIR%"
python -m venv venv
call "%DEPLOY_DIR%\venv\Scripts\activate.bat"
:: 5. 安装 Python 依赖
echo 安装项目依赖...
pip install --upgrade pip -q
pip install -r requirements.txt -q
:: 6. 后台启动 Flask 服务（用 start 命令避免阻塞 Jenkins）
echo 启动 Flask 服务...
start "Flask Web App" "%DEPLOY_DIR%\venv\Scripts\python.exe" "%DEPLOY_DIR%\src\app.py"
:: 7. 验证部署（等待 3 秒后检查端口）
timeout /t 3 /nobreak >nul
netstat -ano | findstr :%PORT% >nul
if %errorlevel% equ 0 (
    echo [92m🎉 部署成功！Windows 访问：http://localhost:%PORT%[0m
) else (
    echo [91m❌ 部署失败！检查日志或端口是否被占用[0m
    exit /b 1
)