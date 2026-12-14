@echo off
rem Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
rem This source file is part of the Cangjie project, licensed under Apache-2.0
rem with Runtime Library Exception.
rem
rem See https://cangjie-lang.cn/pages/LICENSE for license information.
rem
rem Run two overlong links in the same TEMP directory and count retained rsp
rem files. With --save-temps both rsp files should remain and have unique names.

setlocal EnableExtensions EnableDelayedExpansion

set "SRC=%~1"
set "OUT1=%~2"
set "OUT2=%~3"
if not defined SRC set "SRC=main.cj"
if not defined OUT1 set "OUT1=a.exe"
if not defined OUT2 set "OUT2=b.exe"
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

!CJC_CMD! "%SRC%" --verbose --save-temps=. -o "%OUT1%"
set "RC1=!ERRORLEVEL!"
echo TWO_RC1=!RC1!

!CJC_CMD! "%SRC%" --verbose --save-temps=. -o "%OUT2%"
set "RC2=!ERRORLEVEL!"
echo TWO_RC2=!RC2!

set "COUNT=0"
for %%f in ("%TEMP%\cjc-rsp-*.rsp" "cjc-rsp-*.rsp") do (
    if exist "%%~ff" set /a COUNT+=1
)
echo TWO_RC=!RC1!,!RC2!
echo TWO_RSP_COUNT=!COUNT!
exit /b 0
