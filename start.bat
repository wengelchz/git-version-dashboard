@echo off
chcp 65001 >nul
echo ┌──────────────────────────────────┐
echo │     Git 版本总览                  │
echo └──────────────────────────────────┘
echo.

cd /d "%~dp0frontend\build\windows\x64\runner\Release"
start "" frontend.exe
