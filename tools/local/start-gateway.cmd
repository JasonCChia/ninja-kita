@echo off
setlocal
cd /d "%~dp0..\..\app\bin"
if not exist DmEnter-local.exe (
  echo Generate DmEnter-local.exe with: python tools\local\patch_dmenter.py
  exit /b 1
)
for %%N in (01 02 03) do start "DmEnter local %%N" DmEnter-local.exe DmEnter-local%%N.ini
