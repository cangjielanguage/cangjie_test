# Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
# This source file is part of the Cangjie project, licensed under Apache-2.0
# with Runtime Library Exception.
#
# See https://cangjie-lang.cn/pages/LICENSE for license information.
#
# Build an overlong LIBRARY_PATH in PowerShell (cmd's set is limited to 8191
# characters) and invoke cjc.

param(
    [string]$Compiler = "cjc",
    [string]$Options = "",
    [string]$Src = "main.cj",
    [string]$Out = "out.exe",
    [string]$Mode = "plain",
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
$cjcArgs = @($optList)
if ($Mode -eq "space") {
    if (-not (Test-Path -LiteralPath "dir with space")) {
        New-Item -ItemType Directory -Path "dir with space" | Out-Null
    }
    $cjcArgs += @($Src, "--link-option=-L$pad", "--verbose", "-o", "dir with space\out.exe")
} elseif ($Mode -eq "savetemps") {
    $cjcArgs += @($Src, "--link-option=-L$pad", "--verbose", "--save-temps=.", "-o", $Out)
} else {
    $cjcArgs += @($Src, "--link-option=-L$pad", "--verbose", "-o", $Out)
}

$outDir = Split-Path -Parent $Out
if ($outDir -and -not (Test-Path -LiteralPath $outDir)) { New-Item -ItemType Directory -Path $outDir | Out-Null }

& $Compiler @cjcArgs 2>&1 | ForEach-Object { Write-Output $_ }
$rc = $LASTEXITCODE
Write-Output ("LINK_RC=" + $rc)

$found = @()
$found += @(Get-ChildItem -Path $tmp -Filter "cjc-rsp-*.rsp" -ErrorAction SilentlyContinue | Select-Object -ExpandProperty FullName)
$found += @(Get-ChildItem -Path (Get-Location).Path -Filter "cjc-rsp-*.rsp" -ErrorAction SilentlyContinue | Select-Object -ExpandProperty FullName)
$found = @($found | Sort-Object -Unique)
if ($found.Count -gt 0) {
    foreach ($f in $found) {
        Write-Output ("RSP_FILE=$f SIZE=" + (Get-Item -LiteralPath $f).Length)
        $hasArgv0 = Select-String -LiteralPath $f -Pattern "ld.lld" -SimpleMatch -Quiet
        Write-Output ("RSP_ARGV0=" + [int]$hasArgv0)
    }
} else {
    Write-Output "RSP_NONE"
    Write-Output "RSP_ARGV0=0"
}
