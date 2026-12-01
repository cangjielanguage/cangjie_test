# Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
# This source file is part of the Cangjie project, licensed under Apache-2.0
# with Runtime Library Exception.
#
# See https://cangjie-lang.cn/pages/LICENSE for license information.

param(
    [string]$Compiler = "cjc",
    [string]$Options = "",
    [string]$Src = "main.cj",
    [string]$Out1 = "a.exe",
    [string]$Out2 = "b.exe",
    [int]$DirCount = 190,
    [int]$NameLen = 150,
    [int]$PadLen = 5000
)

$ErrorActionPreference = "Stop"

$base = Join-Path $env:SystemDrive "rspx"
if (-not (Test-Path -LiteralPath $base)) {
    New-Item -ItemType Directory -Path $base | Out-Null
}
$root = Join-Path $base ([guid]::NewGuid().ToString("N").Substring(0, 8))
New-Item -ItemType Directory -Path $root | Out-Null
Set-Content -LiteralPath "rsp_root.txt" -Value $root -Encoding ASCII

$prefix = ("d" * $NameLen)
$dirs = New-Object System.Collections.Generic.List[string]
for ($i = 1; $i -le $DirCount; $i++) {
    $d = Join-Path $root ("{0}{1}" -f $prefix, $i)
    New-Item -ItemType Directory -Path $d | Out-Null
    $dirs.Add($d)
}
$env:LIBRARY_PATH = ($dirs -join ";")

$tmp = Join-Path $root "tmp"
New-Item -ItemType Directory -Path $tmp | Out-Null
$env:TEMP = $tmp
$env:TMP = $tmp
$env:TMPDIR = $tmp

$pad = ("a" * $PadLen)
$optList = @()
if ($Options) {
    $optList = @($Options -split '\s+' | Where-Object { $_ -ne "" })
}
$cjcArgs = @($optList) + @($Src, "--link-option=-L$pad", "--verbose", "--save-temps=.", "-o")

& $Compiler @cjcArgs $Out1 2>&1 | ForEach-Object { Write-Output $_ }
$rc1 = $LASTEXITCODE
& $Compiler @cjcArgs $Out2 2>&1 | ForEach-Object { Write-Output $_ }
$rc2 = $LASTEXITCODE

Write-Output ("TWO_RC1=" + $rc1)
Write-Output ("TWO_RC2=" + $rc2)

$rspFiles = @()
$rspFiles += @(Get-ChildItem -Path $tmp -Filter "cjc-rsp-*.rsp" -ErrorAction SilentlyContinue | Select-Object -ExpandProperty FullName)
$rspFiles += @(Get-ChildItem -Path (Get-Location).Path -Filter "cjc-rsp-*.rsp" -ErrorAction SilentlyContinue | Select-Object -ExpandProperty FullName)
$rspFiles = @($rspFiles | Sort-Object -Unique)
Write-Output ("TWO_RSP_COUNT=" + $rspFiles.Count)
