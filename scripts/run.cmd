: << 'BATCH'
@echo off
rem Runs a script of this folder with Bash: run.cmd <script> [argument] [folder]
rem This file is two programs. Windows runs the lines down to BATCH; a shell skips them, because
rem they are a here-document for the command ":", and runs the last line.
setlocal
set "BASH_EXE="

rem Git for Windows, for all users or for this one.
if defined ProgramFiles if exist "%ProgramFiles%\Git\bin\bash.exe" set "BASH_EXE=%ProgramFiles%\Git\bin\bash.exe"
if not defined BASH_EXE if defined ProgramFiles(x86) if exist "%ProgramFiles(x86)%\Git\bin\bash.exe" set "BASH_EXE=%ProgramFiles(x86)%\Git\bin\bash.exe"
if not defined BASH_EXE if defined LOCALAPPDATA if exist "%LOCALAPPDATA%\Programs\Git\bin\bash.exe" set "BASH_EXE=%LOCALAPPDATA%\Programs\Git\bin\bash.exe"

rem Git installed elsewhere: its cmd folder is on the PATH, its Bash is beside that.
if not defined BASH_EXE for /f "delims=" %%G in ('"%SystemRoot%\System32\where.exe" $PATH:git.exe 2^>nul') do if not defined BASH_EXE if exist "%%~dpG..\bin\bash.exe" set "BASH_EXE=%%~dpG..\bin\bash.exe"

rem Any other Bash on the PATH, but not the launchers of WSL, which has another home folder.
rem where.exe is named in full, and $PATH: keeps it from looking in the current folder.
rem The Store's folder may be given by its long or its short name, so the short ones (s) are compared.
set "STORE="
if defined LOCALAPPDATA for %%L in ("%LOCALAPPDATA%\Microsoft\WindowsApps\bash.exe") do set "STORE=%%~dpsL"
if not defined BASH_EXE for /f "delims=" %%B in ('"%SystemRoot%\System32\where.exe" $PATH:bash.exe 2^>nul') do if not defined BASH_EXE if /i not "%%~dpB"=="%SystemRoot%\System32\" if /i not "%%~dpB"=="%SystemRoot%\Sysnative\" if /i not "%%~dpsB"=="%STORE%" set "BASH_EXE=%%B"

rem Without Bash there is nothing to run. A session must start all the same.
if not defined BASH_EXE exit /b 0

rem Each argument goes on in quotes, or Bash would read an apostrophe or a star in a folder's name.
rem A backslash at the end is doubled, or it would escape the closing quote.
set "ARGS="
if not "%~2"=="" set ARGS="%~2"
rem The x is there because cmd cannot take the last character of nothing.
set "FOLDER=x%~3"
if "%FOLDER:~-1%"=="\" set "FOLDER=%FOLDER%\"
if not "%~3"=="" set ARGS=%ARGS% "%FOLDER:~1%"
"%BASH_EXE%" "%~dp0%~1" %ARGS%
exit /b %ERRORLEVEL%
BATCH
script="$(dirname "$0")/$1"
shift
exec bash "$script" "$@"
