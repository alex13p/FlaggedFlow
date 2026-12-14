@echo off
rem Double-click to start FlaggedFlow. Keeps the window open while the app is in use.
title FlaggedFlow server
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0FlaggedFlow-Server.ps1" %*
