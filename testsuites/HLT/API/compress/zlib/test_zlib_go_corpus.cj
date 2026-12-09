/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// DEPENDENCE: go_issue6550.gz
// EXEC: %compiler %import-cangjie-stdx %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args 

import std.fs.*
import std.io.*
import stdx.compress.zlib.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
class TestZlibGoCorpus {
    @TestCase
    func goIssue6550ReservedFlgRejected(): Unit {
        let data = File.readFrom(Path("go_issue6550.gz"))
        var kind = "OK"
        var total: Int64 = 0
        try {
            let d = DecompressInputStream(ByteBuffer(data), wrap: GzipFormat)
            let b = Array<UInt8>(4096, repeat: 0)
            while (true) {
                let n = d.read(b)
                if (n == 0) { break }
                total += n
            }
            d.close()
        } catch (e: ZlibException) {
            kind = "ZLIBEX"
        } catch (e: Exception) {
            kind = "OTHER: " + e.message
        }
        @Assert(kind, "ZLIBEX")
        @Assert(total, 0)
    }
}
