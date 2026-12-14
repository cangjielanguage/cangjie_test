@echo off
rem Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
rem This source file is part of the Cangjie project, licensed under Apache-2.0
rem with Runtime Library Exception.
rem
rem See https://cangjie-lang.cn/pages/LICENSE for license information.
rem
rem Build a LIBRARY_PATH whose expansion overflows the Windows command line,
rem then invoke cjc with the command line passed via CJC_CMD.
rem Modes: plain | savetemps | space

setlocal EnableExtensions EnableDelayedExpansion

set "MODE=%~1"
set "SRC=%~2"
set "OUT=%~3"
if not defined SRC set "SRC=main.cj"
if not defined OUT set "OUT=out.exe"
if not defined CJC_CMD set "CJC_CMD=cjc"

set "BASE=%SystemDrive%\rspx"
if not exist "%BASE%" mkdir "%BASE%" >nul 2>nul
if not exist "%BASE%" set "BASE=%TEMP%\r"
if not exist "%BASE%" mkdir "%BASE%" >nul 2>nul
set "ROOT=%BASE%\%RANDOM%"
if exist "%ROOT%" rd /s /q "%ROOT%"
mkdir "%ROOT%"
> rsp_root.txt echo %ROOT%

rem 5 x 30 = 150 chars, then truncate to 145 to keep full path below MAX_PATH
set "PREFIX="
for /l %%j in (1,1,5) do set "PREFIX=!PREFIX!dddddddddddddddddddddddddddddd"
set "PREFIX=!PREFIX:~0,150!"
for /l %%i in (1,1,190) do mkdir "%ROOT%\!PREFIX!%%i"

set "LIBRARY_PATH="
for /d %%d in ("%ROOT%\*") do set "LIBRARY_PATH=!LIBRARY_PATH!;%%~fd"
set "LIBRARY_PATH=!LIBRARY_PATH:~1!"

set "TEMP=%ROOT%\tmp"
set "TMP=%TEMP%"
set "TMPDIR=%TEMP%"
if not exist "%TEMP%" mkdir "%TEMP%"

set "PAD="
for /l %%p in (1,1,500) do set "PAD=!PAD!aaaaaaaaaa"

if /i "%MODE%"=="space" (
    if not exist "dir with space" mkdir "dir with space"
    !CJC_CMD! "%SRC%" --link-option=-L!PAD! -o "dir with space\out.exe"
) else if /i "%MODE%"=="savetemps" (
    !CJC_CMD! "%SRC%" --link-option=-L!PAD! --verbose --save-temps=. -o "%OUT%"
) else (
    !CJC_CMD! "%SRC%" --link-option=-L!PAD! --verbose -o "%OUT%"
)
set "RC=!ERRORLEVEL!"
echo LINK_RC=!RC!

set "RSP_FOUND="
for %%f in ("%TEMP%\cjc-rsp-*.rsp" "cjc-rsp-*.rsp") do (
    if exist "%%~ff" set "RSP_FOUND=%%~ff"
)
if defined RSP_FOUND (
    for %%s in ("!RSP_FOUND!") do echo RSP_FILE=!RSP_FOUND! SIZE=%%~zs
) else (
    echo RSP_NONE
)
exit /b !RC!
