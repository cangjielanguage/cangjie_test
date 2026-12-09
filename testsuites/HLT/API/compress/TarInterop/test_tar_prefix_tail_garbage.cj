/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// DEPENDENCE: npm_types_babel__helper-plugin-utils.tgz, v_prefixtail.tar.gz
// EXEC: %compiler %import-cangjie-stdx %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args 

import std.fs.*
import std.io.*
import stdx.compress.tar.*
import stdx.compress.zlib.*
import std.unittest.*
import std.unittest.testmacro.*

func openMaybeGz(path: String): InputStream {
    if (path.endsWith(".gz") || path.endsWith(".tgz")) {
        return DecompressInputStream(File(path, Read), wrap: GzipFormat)
    }
    return File(path, Read)
}

func firstEntryName(path: String): String {
    let src = openMaybeGz(path)
    for (e in TarReader(src).iterator()) {
        return e.name
    }
    return "<no-entries>"
}

@Test
class TestTarPrefixTailGarbage {
    @TestCase
    func prefixTailGarbageNameClean(): Unit {
        @Assert(firstEntryName("v_prefixtail.tar.gz"), "babel__helper-plugin-utils")
    }

    @TestCase
    func npmRealworldNamesMatchPython(): Unit {
        var i: Int64 = 0
        var first = ""
        var second = ""
        var kind = "OK"
        try {
            for (e in TarReader(openMaybeGz("npm_types_babel__helper-plugin-utils.tgz")).iterator()) {
                if (i == 0) { first = e.name }
                if (i == 1) { second = e.name }
                i += 1
            }
        } catch (e: TarException) { kind = "TAREX: " + e.message }
        catch (e: IllegalArgumentException) { kind = "IAE: " + e.message }
        catch (e: Exception) { kind = "OTHER: " + e.message }
        @Assert(kind, "OK")
        @Assert(i, 5)
        @Assert(first, "babel__helper-plugin-utils")
        @Assert(second, "babel__helper-plugin-utils/LICENSE")
    }

    @TestCase
    func cleanPrefixNameCorrect(): Unit {
        let payload: Array<UInt8> = "prefix-control".toArray()
        let buf = ByteBuffer()
        let w = TarWriter(buf, TarEntryFormat.Ustar)
        File.writeTo(Path("pf_ctl_src.txt"), payload)
        w.write(File(Path("pf_ctl_src.txt"), Read).info, entryName: "pf_ctl/leaf.txt")
        w.finish()
        File.writeTo(Path("pf_ctl.tar"), readToEnd(buf))
        @Assert(firstEntryName("pf_ctl.tar"), "pf_ctl/leaf.txt")
        removeIfExists(Path("pf_ctl_src.txt"))
        removeIfExists(Path("pf_ctl.tar"))
    }
}
