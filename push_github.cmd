@echo off
setlocal EnableDelayedExpansion
chcp 65001 >nul
cd /d "%~dp0"

set "PROXY_PORT=7897"
set "REMOTE=origin"
set "BRANCH=main"

echo ==================================================
echo   只因幸存者 - 一键提交并推送到 GitHub
echo ==================================================

git rev-parse --is-inside-work-tree >nul 2>&1
if errorlevel 1 (
    echo [错误] 当前目录不是 Git 仓库：%cd%
    goto :end_fail
)

set "GIT_PROXY_ARGS=-c http.postBuffer=524288000"
netstat -ano 2>nul | findstr ":%PROXY_PORT% " | findstr "LISTENING" >nul
if !errorlevel! equ 0 (
    set "GIT_PROXY_ARGS=-c http.proxy=socks5h://127.0.0.1:%PROXY_PORT% -c https.proxy=socks5h://127.0.0.1:%PROXY_PORT% -c http.postBuffer=524288000"
    echo [代理] 已启用 socks5h://127.0.0.1:%PROXY_PORT%
) else (
    echo [代理] 未检测到本地端口 %PROXY_PORT%，将尝试直连 GitHub
)

echo.
echo [状态] 当前变更文件：
git -c core.quotepath=false status -s

set "HAS_CHANGES="
for /f "delims=" %%i in ('git status --porcelain') do set "HAS_CHANGES=1"

if defined HAS_CHANGES (
    echo.
    set "COMMIT_MSG=%~1"
    if "!COMMIT_MSG!"=="" (
        set /p "COMMIT_MSG=请输入提交说明（直接回车使用当前时间）: "
    )
    if "!COMMIT_MSG!"=="" (
        for /f "delims=" %%t in ('powershell -NoProfile -Command "Get-Date -Format 'yyyy-MM-dd HH:mm:ss'"') do set "NOW_STR=%%t"
        set "COMMIT_MSG=Update !NOW_STR!"
    )

    echo.
    echo [提交] 正在暂存并提交：!COMMIT_MSG!
    git add -A
    if errorlevel 1 (
        echo [错误] git add 失败。
        goto :end_fail
    )
    git commit -m "!COMMIT_MSG!"
    if errorlevel 1 (
        echo [错误] git commit 失败。
        goto :end_fail
    )
) else (
    echo （没有新的本地文件改动，将检查并推送未上传的提交）
)

echo.
echo [推送] 正在推送到 %REMOTE%/%BRANCH% ...
git !GIT_PROXY_ARGS! push -u %REMOTE% %BRANCH%
if errorlevel 1 (
    echo.
    echo [错误] 推送失败。请检查：
    echo   1. 本地代理端口 %PROXY_PORT% 是否已开启；
    echo   2. 若已在另一台电脑提交过新代码，请先执行同步：
    echo      git !GIT_PROXY_ARGS! pull --rebase %REMOTE% %BRANCH%
    goto :end_fail
)

echo.
echo [完成] 已成功上传到 GitHub！
if /i "%~2" NEQ "--no-pause" pause
exit /b 0

:end_fail
echo.
if /i "%~2" NEQ "--no-pause" pause
exit /b 1
