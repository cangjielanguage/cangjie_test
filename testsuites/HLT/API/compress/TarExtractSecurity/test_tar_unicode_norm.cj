/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// DEPENDENCE: uni_norm.tar
// EXEC: %compiler %import-cangjie-stdx %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args 

import std.fs.*
import std.io.*
import stdx.compress.tar.*
import std.unittest.*
import std.unittest.testmacro.*

func concatBytes(parts: Array<Array<UInt8>>): Array<UInt8> {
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

func equals(a: Array<UInt8>, b: Array<UInt8>): Bool {
    if (a.size != b.size) { return false }
    var i: Int64 = 0
    while (i < a.size) {
        if (a[i] != b[i]) { return false }
        i += 1
    }
    return true
}

func nfcName(): Array<UInt8> {
    return concatBytes([[0x63, 0x61, 0x66, 0x65], [0xC3, 0xA9], [0x2E, 0x74, 0x78, 0x74]])
}

func nfdName(): Array<UInt8> {
    return concatBytes([[0x63, 0x61, 0x66, 0x65], [0x65, 0xCC, 0x81], [0x2E, 0x74, 0x78, 0x74]])
}

@When[os == "Windows"]
@Test
class TestTarUnicodeNorm {
    @TestCase
    func nfcAndNfdExtractAsDistinctFiles(): Unit {
        try { removeIfExists(Path("uni_hlt_dest"), recursive: true) } catch (e: Exception) { }
        Directory.create(Path("uni_hlt_dest"))
        var kind = "OK"
        try {
            Tar.extract(fromTar: "uni_norm.tar", destDir: "uni_hlt_dest", overwrite: false)
        } catch (e: TarException) { kind = "TAREX: " + e.message }
        catch (e: Exception) { kind = "OTHER: " + e.message }
        @Assert(kind, "OK")
        let nfcPath = "uni_hlt_dest/" + String.fromUtf8(nfcName())
        let nfdPath = "uni_hlt_dest/" + String.fromUtf8(nfdName())
        @Assert(exists(Path(nfcPath)))
        @Assert(exists(Path(nfdPath)))
        @Assert(equals(File.readFrom(Path(nfcPath)), [0x4E, 0x46, 0x43]))
        @Assert(equals(File.readFrom(Path(nfdPath)), [0x4E, 0x46, 0x44]))
    }

    @TestCase
    func nfcOverwriteTrueLastWinsContentIntact(): Unit {
        try { removeIfExists(Path("uni_hlt_dest2"), recursive: true) } catch (e: Exception) { }
        Directory.create(Path("uni_hlt_dest2"))
        var kind = "OK"
        try {
            Tar.extract(fromTar: "uni_norm.tar", destDir: "uni_hlt_dest2", overwrite: true)
        } catch (e: TarException) { kind = "TAREX: " + e.message }
        catch (e: Exception) { kind = "OTHER: " + e.message }
        @Assert(kind, "OK")
        @Assert(equals(File.readFrom(Path("uni_hlt_dest2/" + String.fromUtf8(nfcName()))), [0x4E, 0x46, 0x43]))
        @Assert(equals(File.readFrom(Path("uni_hlt_dest2/" + String.fromUtf8(nfdName()))), [0x4E, 0x46, 0x44]))
    }
}
