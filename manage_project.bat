@echo off
setlocal enabledelayedexpansion
cd /d %~dp0
title AHDI-CV Management Tool
set REPO_URL=https://github.com/MrAhdyourse/myportofolio-interaktif.git
set RESTORE_DIR=.restore_points\latest

:MENU
cls
echo ======================================================
echo           PROJECT MANAGEMENT TOOL (Astro)
echo ======================================================
echo  [1] Build and Push to GitHub (Automated)
echo  [2] Run Local Server (Host ^& Network Access)
echo  [3] Save Restore Point (Snapshot Current State)
echo  [4] Restore Project (Replace from Snapshot)
echo  [5] Exit
echo ======================================================
echo.
set /p choice="Select an option (1-5): "

if "%choice%"=="1" goto BUILD_PUSH
if "%choice%"=="2" goto RUN_SERVER
if "%choice%"=="3" goto SAVE_POINT
if "%choice%"=="4" goto RESTORE_POINT
if "%choice%"=="5" exit
echo Invalid choice, try again.
timeout /t 2 >nul
goto MENU

:BUILD_PUSH
cls
echo [STEP 1/3] Building project...
call npm run build
if %ERRORLEVEL% neq 0 (
    echo.
    echo [ERROR] Build failed. Aborting push.
    pause
    goto MENU
)

echo.
echo [STEP 2/3] Checking Git configuration...
if not exist .git (
    echo Initializing new Git repository...
    git init
)

git remote get-url origin >nul 2>&1
if %ERRORLEVEL% neq 0 (
    echo Adding remote origin...
    git remote add origin %REPO_URL%
) else (
    echo Updating remote origin...
    git remote set-url origin %REPO_URL%
)

echo.
echo [STEP 3/3] Pushing to GitHub...
git branch -M main
git add .
git commit -m "Auto-build and push: %date% %time%"
git push -u origin main

echo.
echo Done! Build and Push process completed.
pause
goto MENU

:RUN_SERVER
cls
echo Starting local server with network access...
echo You can access this from other devices on your Wi-Fi/Network.
echo.
call npm run dev -- --host
pause
goto MENU

:SAVE_POINT
cls
echo Creating Restore Point...
echo This will take a snapshot of your source files (excluding node_modules).
echo.
if not exist %RESTORE_DIR% mkdir %RESTORE_DIR%

:: Robocopy is the most professional way to copy files in Windows CLI
:: /E copies subdirectories (including empty ones)
:: /XD excludes directories (node_modules, .git, dist, .astro)
:: /R:0 /W:0 avoids hanging on locked files
robocopy . %RESTORE_DIR% /E /XD node_modules .git dist .astro /R:0 /W:0

echo.
echo [SUCCESS] Restore point saved to: %RESTORE_DIR%
pause
goto MENU

:RESTORE_POINT
cls
echo [WARNING] YOU ARE ABOUT TO RESTORE YOUR PROJECT.
echo This will REPLACE current files with the latest Restore Point.
echo.
if not exist %RESTORE_DIR% (
    echo [ERROR] No restore point found. Please save one first.
    pause
    goto MENU
)

set /p confirm="Are you sure you want to restore? (Y/N): "
if /i "%confirm%" neq "Y" goto MENU

echo.
echo Restoring...
:: /MIR mirrors the directory (replaces everything in destination with source)
robocopy %RESTORE_DIR% . /MIR /XD node_modules .git dist .astro /R:0 /W:0

echo.
echo [SUCCESS] Project restored to the last saved state.
pause
goto MENU
