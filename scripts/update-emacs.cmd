@echo off
rem Double-click or run from any shell; passes args through to update-emacs.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0update-emacs.ps1" %*
