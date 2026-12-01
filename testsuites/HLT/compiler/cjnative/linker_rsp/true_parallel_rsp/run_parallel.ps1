# Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
# This source file is part of the Cangjie project, licensed under Apache-2.0
# with Runtime Library Exception.
#
# See https://cangjie-lang.cn/pages/LICENSE for license information.
#
# Build an overlong LIBRARY_PATH, then start two cjc processes concurrently
# with the same TEMP directory and verify both rsp files survive.

param(
    [string]$Compiler = "cjc",
    [string]$Options = "",
    [string]$Src = "main.cj",
    [string]$Out1 = "p1.exe",
    [string]$Out2 = "p2.exe",
    [int]$Iterations = 5,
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

$args1 = @($optList) + @($Src, "--link-option=-L$pad", "--verbose", "--save-temps=.", "-o", $Out1)
$args2 = @($optList) + @($Src, "--link-option=-L$pad", "--verbose", "--save-temps=.", "-o", $Out2)

$allOk = 1
for ($i = 1; $i -le $Iterations; $i++) {
    $before = @(Get-ChildItem -Path $tmp, (Get-Location).Path -Filter "cjc-rsp-*.rsp" -ErrorAction SilentlyContinue | Select-Object -ExpandProperty FullName | Sort-Object -Unique).Count
    $p1 = Start-Process -FilePath $Compiler -ArgumentList $args1 -NoNewWindow -PassThru
    $p2 = Start-Process -FilePath $Compiler -ArgumentList $args2 -NoNewWindow -PassThru
    $p1.WaitForExit()
    $p2.WaitForExit()
    $exe1 = [int](Test-Path -LiteralPath $Out1)
    $exe2 = [int](Test-Path -LiteralPath $Out2)
    $after = @(Get-ChildItem -Path $tmp, (Get-Location).Path -Filter "cjc-rsp-*.rsp" -ErrorAction SilentlyContinue | Select-Object -ExpandProperty FullName | Sort-Object -Unique).Count
    Write-Output ("PAR_ITER_${i}_BEFORE=$before AFTER=$after EXE1=$exe1 EXE2=$exe2")
    if ($after -ne ($before + 2) -or $exe1 -ne 1 -or $exe2 -ne 1) {
        $allOk = 0
    }
}

$rspFiles = @(Get-ChildItem -Path $tmp, (Get-Location).Path -Filter "cjc-rsp-*.rsp" -ErrorAction SilentlyContinue | Select-Object -ExpandProperty FullName | Sort-Object -Unique)
Write-Output ("PAR_ITER=" + $Iterations)
Write-Output ("PAR_RSP_COUNT=" + $rspFiles.Count)
Write-Output ("PAR_ALL_OK=" + $allOk)
