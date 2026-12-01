@echo off
rem Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
rem This source file is part of the Cangjie project, licensed under Apache-2.0
rem with Runtime Library Exception.
rem
rem See https://cangjie-lang.cn/pages/LICENSE for license information.
rem
rem Build a LIBRARY_PATH that stays clearly below the rsp threshold and verify
rem that the linker is invoked without a response file.

setlocal EnableExtensions EnableDelayedExpansion

set "SRC=%~1"
set "OUT=%~2"
if not defined SRC set "SRC=main.cj"
if not defined OUT set "OUT=out.exe"
if not defined CJC_CMD set "CJC_CMD=cjc"

set "BASE=%SystemDrive%\r"
if not exist "%BASE%" mkdir "%BASE%" >nul 2>nul
if not exist "%BASE%" set "BASE=%TEMP%\r"
if not exist "%BASE%" mkdir "%BASE%" >nul 2>nul
set "ROOT=%BASE%\%RANDOM%"
if exist "%ROOT%" rd /s /q "%ROOT%"
mkdir "%ROOT%"
> rsp_root.txt echo %ROOT%

rem 5 x 30 = 150 chars, truncated to 145; 150 dirs stay below the threshold
set "PREFIX="
for /l %%j in (1,1,5) do set "PREFIX=!PREFIX!dddddddddddddddddddddddddddddd"
set "PREFIX=!PREFIX:~0,145!"
for /l %%i in (1,1,150) do mkdir "%ROOT%\!PREFIX!%%i"

set "LIBRARY_PATH="
for /d %%d in ("%ROOT%\*") do set "LIBRARY_PATH=!LIBRARY_PATH!;%%~fd"
set "LIBRARY_PATH=!LIBRARY_PATH:~1!"

set "TEMP=%ROOT%\tmp"
set "TMP=%TEMP%"
set "TMPDIR=%TEMP%"
if not exist "%TEMP%" mkdir "%TEMP%"

!CJC_CMD! "%SRC%" --verbose -o "%OUT%"
set "RC=!ERRORLEVEL!"
echo BT_RC=!RC!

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
