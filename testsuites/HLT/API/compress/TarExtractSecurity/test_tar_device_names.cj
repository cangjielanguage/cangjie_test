/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime License Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// DEPENDENCE: quirks_CON_txt.tar, quirks_AUX.tar, quirks_LPT1.tar, quirks_PRN.tar
// EXEC: %compiler %import-cangjie-stdx %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import std.fs.*
import std.io.*
import stdx.compress.*
import stdx.compress.tar.*
import std.unittest.*
import std.unittest.testmacro.*

func extractDevice(tar: String, dest: String, name: String): (String, Bool) {
    var kind = "OK"
    var contentOk = false
    try {
        Tar.extract(fromTar: tar, destDir: dest, overwrite: true)
        contentOk = File.readFrom(Path(dest + "/" + name)) == "q".toArray()
    } catch (e2: TarException) {
        kind = "TAREX"
    } catch (e2: Exception) {
        kind = "OTHER"
    }
    return (kind, contentOk)
}

@Test
class TestTarDeviceNames {
    @TestCase
    func conTxtExtractReadable(): Unit {
        removeIfExists(Path("dn_con"), recursive: true)
        let (k, c) = extractDevice("quirks_CON_txt.tar", "dn_con", "CON.txt")
        println("CON.txt: kind=${k} contentOk=${c}")
        removeIfExists(Path("dn_con"), recursive: true)
        @Assert(k, "OK")
        @Assert(c, true)
    }

    @TestCase
    func auxExtractReadable(): Unit {
        removeIfExists(Path("dn_aux"), recursive: true)
        let (k, c) = extractDevice("quirks_AUX.tar", "dn_aux", "AUX")
        println("AUX: kind=${k} contentOk=${c}")
        removeIfExists(Path("dn_aux"), recursive: true)
        @Assert(k, "OK")
        @Assert(c, true)
    }

    @TestCase
    func lpt1ExtractReadable(): Unit {
        removeIfExists(Path("dn_lpt1"), recursive: true)
        let (k, c) = extractDevice("quirks_LPT1.tar", "dn_lpt1", "LPT1")
        println("LPT1: kind=${k} contentOk=${c}")
        removeIfExists(Path("dn_lpt1"), recursive: true)
        @Assert(k, "OK")
        @Assert(c, true)
    }

    @TestCase
    func prnExtractReadable(): Unit {
        removeIfExists(Path("dn_prn"), recursive: true)
        let (k, c) = extractDevice("quirks_PRN.tar", "dn_prn", "PRN")
        println("PRN: kind=${k} contentOk=${c}")
        removeIfExists(Path("dn_prn"), recursive: true)
        @Assert(k, "OK")
        @Assert(c, true)
    }
}
