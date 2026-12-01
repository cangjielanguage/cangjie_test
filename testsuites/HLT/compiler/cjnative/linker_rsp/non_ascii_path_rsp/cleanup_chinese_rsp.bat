@echo off
rem Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
rem This source file is part of the Cangjie project, licensed under Apache-2.0
rem with Runtime Library Exception.
rem
rem See https://cangjie-lang.cn/pages/LICENSE for license information.

setlocal
set "ROOT="
if exist rsp_root.txt set /p ROOT=<rsp_root.txt
if defined ROOT if exist "%ROOT%" rd /s /q "%ROOT%"
if exist rsp_root.txt del /f /q rsp_root.txt
if exist cjc-rsp-*.rsp del /f /q cjc-rsp-*.rsp
set "CNDIR="
if exist cn_dir.txt set /p CNDIR=<cn_dir.txt
if defined CNDIR if exist "%CNDIR%" rd /s /q "%CNDIR%"
if exist cn_dir.txt del /f /q cn_dir.txt
if not "%~1"=="" if exist "%~1" rd /s /q "%~1"
exit /b 0
