@echo off
rem Runs bootstrap.ps1 with a process-only execution policy bypass, so it
rem works on machines where scripts are disabled. Run from an elevated prompt.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0bootstrap.ps1" %*
