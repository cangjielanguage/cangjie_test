/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC: %compiler %import-cangjie-stdx %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args 

import std.fs.*
import std.io.*
import stdx.compress.tar.*
import std.unittest.*
import std.unittest.testmacro.*

func concatParts(parts: Array<Array<UInt8>>): Array<UInt8> {
    var total: Int64 = 0
    for (p in parts) { total += p.size }
    let out = Array<UInt8>(total, repeat: 0)
    var off: Int64 = 0
    for (p in parts) {
        var i: Int64 = 0
        while (i < p.size) { out[off + i] = p[i]; i += 1 }
        off += p.size
    }
    return out
}

func hardlinkHeader(name: String, linkName: String): Array<UInt8> {
    let h = Array<UInt8>(512, repeat: 0)
    let nb = name.toArray()
    var i: Int64 = 0
    while (i < nb.size && i < 100) { h[i] = nb[i]; i += 1 }
    i = 0
    while (i < 7) { h[100 + i] = 0x30; i += 1 }
    h[107] = 0x00
    i = 0
    while (i < 7) { h[108 + i] = 0x30; h[116 + i] = 0x30; i += 1 }
    h[115] = 0x00; h[123] = 0x00
    i = 0
    while (i < 11) { h[124 + i] = 0x30; i += 1 }
    h[135] = 0x00
    i = 0
    while (i < 11) { h[136 + i] = 0x30; i += 1 }
    h[147] = 0x00
    h[156] = 0x31  // typeflag hardlink
    let lb = linkName.toArray()
    i = 0
    while (i < lb.size && i < 100) { h[157 + i] = lb[i]; i += 1 }
    let magic: Array<UInt8> = [0x75, 0x73, 0x74, 0x61, 0x72]
    i = 0
    while (i < 5) { h[257 + i] = magic[i]; i += 1 }
    h[262] = 0x00
    h[263] = 0x30; h[264] = 0x30
    i = 148
    while (i < 156) { h[i] = 0x20; i += 1 }
    var sum: Int64 = 0
    i = 0
    while (i < 512) { sum += Int64(h[i]); i += 1 }
    let chk = Array<UInt8>(8, repeat: 0x00)
    chk[6] = 0x20
    var v = sum
    var d: Int64 = 5
    while (d >= 0) { chk[d] = 0x30 + UInt8(v % 8); v = v / 8; d -= 1 }
    i = 0
    while (i < 8) { h[148 + i] = chk[i]; i += 1 }
    return h
}

@Test
class TestTarHardlinkLinknameGuard {
    @TestCase
    func hardlinkLinknameTraversalBlocked(): Unit {
        File.writeTo(Path("hlg_guard.tar"),
            concatParts([hardlinkHeader("hl.txt", "../outside.txt"), Array<UInt8>(1024, repeat: 0)]))
        try { removeIfExists(Path("hlg_parent"), recursive: true) } catch (e: Exception) { }
        Directory.create(Path("hlg_parent"))
        Directory.create(Path("hlg_parent/hl_dest"))
        var kind = "OK"
        try {
            Tar.extract(fromTar: "hlg_guard.tar", destDir: "hlg_parent/hl_dest", overwrite: false)
        } catch (e: TarException) { kind = "TAREX: " + e.message }
        catch (e: FSException) { kind = "FSX: " + e.message }
        catch (e: Exception) { kind = "OTHER: " + e.message }
        println("   [probe] " + kind)
        @Assert(kind.startsWith("TAREX"))
        @Assert(exists(Path("hlg_parent/hl_dest/hl.txt")), false)
        @Assert(exists(Path("hlg_parent/outside.txt")), false)
    }
}
