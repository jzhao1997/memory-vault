: << 'BATCH'
@echo off
rem Runs a script of this folder with Bash: run.cmd <script> [arguments]
rem This file is two programs. Windows runs the lines down to BATCH; a shell skips them, because
rem they are a here-document for the command ":", and runs the last line.
setlocal
set "BASH_EXE="

rem Git for Windows, for all users or for this one.
if defined ProgramFiles if exist "%ProgramFiles%\Git\bin\bash.exe" set "BASH_EXE=%ProgramFiles%\Git\bin\bash.exe"
if not defined BASH_EXE if defined ProgramFiles(x86) if exist "%ProgramFiles(x86)%\Git\bin\bash.exe" set "BASH_EXE=%ProgramFiles(x86)%\Git\bin\bash.exe"
if not defined BASH_EXE if defined LOCALAPPDATA if exist "%LOCALAPPDATA%\Programs\Git\bin\bash.exe" set "BASH_EXE=%LOCALAPPDATA%\Programs\Git\bin\bash.exe"

rem Any other Bash on the PATH, but not the launchers of WSL, which has another home folder.
rem where.exe is named in full, and $PATH: keeps it from looking in the current folder.
if not defined BASH_EXE for /f "delims=" %%B in ('"%SystemRoot%\System32\where.exe" $PATH:bash.exe 2^>nul') do if not defined BASH_EXE if /i not "%%~dpB"=="%SystemRoot%\System32\" if /i not "%%~dpB"=="%SystemRoot%\Sysnative\" if /i not "%%~dpB"=="%LOCALAPPDATA%\Microsoft\WindowsApps\" set "BASH_EXE=%%B"

rem Without Bash there is nothing to run. A session must start all the same.
if not defined BASH_EXE exit /b 0

"%BASH_EXE%" "%~dp0%~1" %2 %3 %4 %5 %6 %7 %8 %9
exit /b %ERRORLEVEL%
BATCH
script="$(dirname "$0")/$1"
shift
exec bash "$script" "$@"
