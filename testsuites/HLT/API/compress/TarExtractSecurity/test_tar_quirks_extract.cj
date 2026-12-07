/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime License Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// DEPENDENCE: quirks_illegal_lt_gt.tar, quirks_CON_txt.tar
// EXEC: %compiler %import-cangjie-stdx %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args

import std.fs.*
import std.io.*
import stdx.compress.*
import stdx.compress.tar.*
import std.unittest.*
import std.unittest.testmacro.*

func extractKind(tar: String, dest: String): String {
    var kind = "OK"
    try {
        Tar.extract(fromTar: tar, destDir: dest, overwrite: true)
    } catch (e2: TarException) {
        kind = "TAREX"
    } catch (e2: Exception) {
        kind = "OTHER"
    }
    return kind
}

@Test
class TestTarQuirksExtract {
    @TestCase
    func illegalCharEntriesThrowTarException(): Unit {
        removeIfExists(Path("qx_illegal"), recursive: true)
        let k = extractKind("quirks_illegal_lt_gt.tar", "qx_illegal")
        println("quirks illegal: kind=${k}")
        removeIfExists(Path("qx_illegal"), recursive: true)
        @Assert(k, "TAREX")
    }

    @TestCase
    func reservedNameWithExtensionReadable(): Unit {
        removeIfExists(Path("qx_con"), recursive: true)
        let k = extractKind("quirks_CON_txt.tar", "qx_con")
        var contentOk = false
        if (k == "OK") {
            contentOk = File.readFrom(Path("qx_con/CON.txt")) == "q".toArray()
        }
        println("quirks CON.txt: kind=${k} contentOk=${contentOk}")
        removeIfExists(Path("qx_con"), recursive: true)
        @Assert(k, "OK")
        @Assert(contentOk, true)
    }
}
