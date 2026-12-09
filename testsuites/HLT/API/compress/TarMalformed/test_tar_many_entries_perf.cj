/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// DEPENDENCE: entries_10000.tar
// EXEC: %compiler %import-cangjie-stdx %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt %run_args 

import std.fs.*
import std.io.*
import std.time.*
import stdx.compress.tar.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
class TestTarManyEntriesPerf {
    @TestCase
    func tenThousandEntriesParseLinear(): Unit {
        let t0 = DateTime.now()
        var count: Int64 = 0
        for (e in TarReader(File("entries_10000.tar", Read)).iterator()) {
            count += 1
            if (let Some(s) <- e.stream) {
                let b = Array<UInt8>(4096, repeat: 0)
                while (true) { let n = s.read(b); if (n == 0) { break } }
            }
        }
        let elapsedMs = (DateTime.now() - t0).toMilliseconds()
        @Assert(count, 10000)
        @Assert(elapsedMs < 30000)
    }
}
