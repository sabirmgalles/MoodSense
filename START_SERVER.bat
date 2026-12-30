@echo off
chcp 65001 >nul
title MoodSense AI - first-time setup  -  Created by Sabir MGALLES
cd /d "%~dp0backend"

where python >nul 2>nul
if errorlevel 1 (
  echo [ERROR] Python is not installed. Install Python 3.12 from python.org
  echo         and tick "Add python.exe to PATH", then double-click MoodSense.vbs again.
  pause & exit /b 1
)

if not exist venv\Scripts\python.exe (
  echo Creating virtual environment...
  python -m venv venv || ( echo [ERROR] Could not create venv & pause & exit /b 1 )
)
set PY=venv\Scripts\python.exe

if not exist venv\.core_ok (
  echo.
  echo [1/2] Installing core packages ^(fast^)...
  %PY% -m pip install --upgrade pip
  %PY% -m pip install -r requirements-core.txt
  if errorlevel 1 ( echo [ERROR] Core install failed. Check your internet and retry. & pause & exit /b 1 )
  echo ok> venv\.core_ok
)

if not exist venv\.ai_ok (
  if not exist venv\.ai_skip (
    echo.
    echo [2/2] Installing face-emotion AI ^(big download, a few minutes, only once^)...
    %PY% -m pip install -r requirements-ai.txt
    if errorlevel 1 (
      echo.
      echo [WARNING] The face AI could not be installed ^(often a Python version issue: use Python 3.12^).
      echo           The app still works: login, chat, music, journal. Mood scan will show a message.
      echo skip> venv\.ai_skip
      timeout /t 6 >nul
    ) else (
      echo ok> venv\.ai_ok
    )
  )
)

echo.
echo Setup finished. Opening MoodSense AI...
start "" wscript.exe "%~dp0MoodSense.vbs"
exit /b 0
