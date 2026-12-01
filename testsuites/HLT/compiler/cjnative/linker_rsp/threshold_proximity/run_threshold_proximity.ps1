# Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
# This source file is part of the Cangjie project, licensed under Apache-2.0
# with Runtime Library Exception.
#
# See https://cangjie-lang.cn/pages/LICENSE for license information.
#
# Approximate threshold test: build a long LIBRARY_PATH, binary-search the
# length of one tuning directory to locate the first @rsp switch point, then
# report how close that switch point is to the configured target.

param(
    [string]$Compiler = "cjc",
    [string]$Options = "",
    [string]$Src = "main.cj",
    [string]$Out = "tp.exe",
    [int]$Target = 32000,
    [int]$Tolerance = 1024,
    [int]$MaxTune = 240
)

$ErrorActionPreference = "Stop"

$base = Join-Path $env:SystemDrive "r"
if (-not (Test-Path -LiteralPath $base)) {
    New-Item -ItemType Directory -Path $base | Out-Null
}
$root = Join-Path $base ([guid]::NewGuid().ToString("N").Substring(0, 8))
New-Item -ItemType Directory -Path $root | Out-Null
Set-Content -LiteralPath "rsp_root.txt" -Value $root -Encoding ASCII

$script:Compiler = $Compiler
$script:Src = $Src
$script:Out = $Out
$script:Target = $Target
$script:Tolerance = $Tolerance
$script:MaxTune = $MaxTune
$script:root = $root
$script:optList = @()
if ($Options) {
    $script:optList = @($Options -split '\s+' | Where-Object { $_ -ne "" })
}

$fixedAll = New-Object System.Collections.Generic.List[string]
$prefix = ("d" * 145)
for ($i = 1; $i -le 189; $i++) {
    $d = Join-Path $root ("{0}{1}" -f $prefix, $i)
    New-Item -ItemType Directory -Path $d | Out-Null
    $fixedAll.Add($d)
}

$tmp = Join-Path $root "tmp"
New-Item -ItemType Directory -Path $tmp | Out-Null
$env:TEMP = $tmp
$env:TMP = $tmp
$env:TMPDIR = $tmp

$script:tunePath = $null
$script:fixed = @()
$script:envLib = ""

function Set-Tune([int]$len) {
    if ($len -lt 1) { $len = 1 }
    if ($script:tunePath -and (Test-Path -LiteralPath $script:tunePath)) {
        Remove-Item -LiteralPath $script:tunePath -Recurse -Force
    }
    $name = ("t" * $len)
    $p = Join-Path $script:root $name
    New-Item -ItemType Directory -Path $p | Out-Null
    $script:tunePath = $p
    $script:envLib = ((@($script:fixed) + @($p)) -join ";")
}

function Probe {
    $env:LIBRARY_PATH = $script:envLib
    $a = @($script:optList) + @($script:Src, "--verbose", "-o", $script:Out)
    $output = (& $script:Compiler @a 2>&1 | Out-String -Width 1000000)
    $triggered = ($output -match '@.*cjc-rsp-.*\.rsp')
    $len = 0
    if (-not $triggered) {
        $line = ($output -split "`r?`n" | Where-Object { $_ -match 'ld\.lld' } | Sort-Object Length -Descending | Select-Object -First 1)
        if ($line) { $len = $line.Trim().Length }
    }
    [pscustomobject]@{ Triggered = $triggered; Length = $len }
}

$fixedCount = 189
$probe = $null
while ($fixedCount -ge 180) {
    $script:fixed = @($fixedAll[0..($fixedCount - 1)])
    Set-Tune 1
    $probe = Probe
    if (-not $probe.Triggered) { break }
    $fixedCount--
}

if ($probe.Triggered) {
    Write-Output "TP_REASON=base_already_over_threshold"
    Write-Output "TP_OK=0"
    exit 0
}
if ($probe.Length -le 0) {
    Write-Output "TP_REASON=no_verbose_link_line"
    Write-Output "TP_OK=0"
    exit 0
}

$low = 1
$high = $script:MaxTune
$lowLen = $probe.Length
$bestLow = 1
$bestHigh = $null
while ($low -le $high) {
    $mid = [int](($low + $high) / 2)
    Set-Tune $mid
    $r = Probe
    if ($r.Triggered) {
        $bestHigh = $mid
        $high = $mid - 1
    } else {
        if ($r.Length -gt 0) { $lowLen = $r.Length }
        $bestLow = $mid
        $low = $mid + 1
    }
}

if ($null -eq $bestHigh) {
    Write-Output "TP_REASON=never_triggered"
    Write-Output "TP_OK=0"
    exit 0
}

$switch = $lowLen + ($bestHigh - $bestLow)
$delta = $switch - $script:Target
$ok = ([math]::Abs($delta) -le $script:Tolerance)

Write-Output ("TP_LOW_LEN=" + $lowLen)
Write-Output ("TP_LOW_TUNE=" + $bestLow)
Write-Output ("TP_HIGH_TUNE=" + $bestHigh)
Write-Output ("TP_SWITCH_EST=" + $switch)
Write-Output ("TP_DELTA=" + $delta)
Write-Output ("TP_TOLERANCE=" + $script:Tolerance)
Write-Output ("TP_OK=" + [int]$ok)
