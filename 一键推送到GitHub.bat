@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion
cd /d "%~dp0"

echo ==================================================
echo   Ritual Cards Studio - GitHub + Netlify 一键部署
echo ==================================================
echo.

if not exist ".git" (
  git init -b main
)

:: 仅在当前文件夹 .git/config 中检查/写入作者信息，不修改 C 盘全局配置
for /f "delims=" %%i in ('git config user.name 2^>nul') do set "GIT_NAME=%%i"
for /f "delims=" %%i in ('git config user.email 2^>nul') do set "GIT_EMAIL=%%i"

if "%GIT_NAME%"=="" (
  set /p "GIT_NAME=请输入 Git 提交署名（例如你的 GitHub 用户名）: "
  if not "!GIT_NAME!"=="" git config --local user.name "!GIT_NAME!"
)
if "%GIT_EMAIL%"=="" (
  set /p "GIT_EMAIL=请输入 Git 提交邮箱（例如你的 GitHub 邮箱）: "
  if not "!GIT_EMAIL!"=="" git config --local user.email "!GIT_EMAIL!"
)

for /f "delims=" %%i in ('git remote get-url origin 2^>nul') do set "CUR_REMOTE=%%i"

if not "%CUR_REMOTE%"=="" (
  echo 当前已绑定远程仓库: %CUR_REMOTE%
  set /p "REPO_URL=直接回车使用当前仓库，或粘贴新的 GitHub 仓库地址: "
  if "!REPO_URL!"=="" set "REPO_URL=%CUR_REMOTE%"
) else (
  set /p "REPO_URL=请粘贴你的 GitHub 仓库地址（例如 https://github.com/你的账号/ritual-cards-studio.git）: "
)

if "%REPO_URL%"=="" (
  echo [提示] 未填写远程仓库地址，仅完成本地 Git 检查。
  pause
  exit /b 1
)

if /i not "%REPO_URL%"=="%CUR_REMOTE%" (
  git remote remove origin 2>nul
  git remote add origin "%REPO_URL%"
)

git add .
git diff --cached --quiet
if errorlevel 1 (
  git commit -m "chore: add ritual cards studio mobile portal and netlify config"
  if errorlevel 1 (
    echo [错误] 提交失败，请检查上方的 Git 提示。
    pause
    exit /b 1
  )
) else (
  echo [提示] 没有新的改动需要提交，准备直接推送...
)

echo.
echo 正在检查远程仓库分支...
git ls-remote --heads origin main | findstr /r "refs/heads/main" >nul 2>nul
if not errorlevel 1 (
  echo 检测到远程已有 main 分支，正在同步合并...
  git pull origin main --allow-unrelated-histories --no-edit
  if errorlevel 1 (
    echo [错误] 合并远程 main 分支失败，请检查冲突或仓库地址是否正确。
    pause
    exit /b 1
  )
)

echo.
echo 正在推送到 GitHub (main)...
git push -u origin main
if errorlevel 1 (
  echo [错误] 推送失败，请确认已完成 GitHub 登录授权且仓库地址正确。
  pause
  exit /b 1
)

set "CLEAN_URL=%REPO_URL%"
if "%CLEAN_URL:~-4%"==".git" set "CLEAN_URL=%CLEAN_URL:~0,-4%"
set "NETLIFY_URL=https://app.netlify.com/start/deploy?repository=%CLEAN_URL%"

echo.
echo ==================================================
echo   GitHub 推送成功！
echo   即将打开 Netlify 一键部署页：
echo   %NETLIFY_URL%
echo   （如果是私有仓库，可在 Netlify 点击 Import an existing project）
echo ==================================================
start "" "%NETLIFY_URL%"
pause
