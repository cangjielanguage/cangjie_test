@echo off
rem Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
rem This source file is part of the Cangjie project, licensed under Apache-2.0
rem with Runtime Library Exception.
rem
rem See https://cangjie-lang.cn/pages/LICENSE for license information.
rem
rem Build an overlong LIBRARY_PATH and link into a directory whose name contains
rem spaces, hash, single quote, parentheses and brackets. Also pass a -L path
rem ending with a backslash to exercise trailing-backslash escaping.

setlocal EnableExtensions EnableDelayedExpansion

set "SRC=%~1"
set "DIR=%~2"
if not defined SRC set "SRC=main.cj"
if not defined DIR set "DIR=dir with space"
if not defined CJC_CMD set "CJC_CMD=cjc"

set "BASE=%SystemDrive%\r"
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
set "PREFIX=!PREFIX:~0,145!"
for /l %%i in (1,1,190) do mkdir "%ROOT%\!PREFIX!%%i"

set "LIBRARY_PATH="
for /d %%d in ("%ROOT%\*") do set "LIBRARY_PATH=!LIBRARY_PATH!;%%~fd"
set "LIBRARY_PATH=!LIBRARY_PATH:~1!"

set "TEMP=%ROOT%\tmp"
set "TMP=%TEMP%"
set "TMPDIR=%TEMP%"
if not exist "%TEMP%" mkdir "%TEMP%"

if not exist "%DIR%" mkdir "%DIR%"

rem The double backslash before the closing quote passes one trailing backslash.
!CJC_CMD! "%SRC%" -L "%DIR%\\" -o "%DIR%\out.exe" --verbose --save-temps=.
set "RC=!ERRORLEVEL!"
echo SP_RC=!RC!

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
