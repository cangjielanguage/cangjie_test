/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args 

import std.io.*
import std.env.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
class TestConsoleWrappers {
    @TestCase
    func directWriteAndFlush(): Unit {
        let out = getStdOut()
        var threw = ""
        try {
            out.write("hlt-console-direct\n".toArray())
            out.flush()
        } catch (e: Exception) {
            threw = e.toString()
        }
        @Expect(threw, "")
    }

    @TestCase
    func copyToStdout(): Unit {
        let out = getStdOut()
        let bb = ByteBuffer("hlt-console-copy\n".toArray())
        var n = Int64.Min
        var threw = ""
        try {
            n = copy(bb, to: out)
        } catch (e: Exception) {
            threw = e.toString()
        }
        @Expect(threw, "")
        @Expect(n, 17)
    }

    @TestCase
    func multiTeeToStdout(): Unit {
        let out = getStdOut()
        let tee = ByteBuffer()
        let multi = MultiOutputStream([tee, out])
        var threw = ""
        try {
            multi.write("hlt-console-tee\n".toArray())
            multi.flush()
        } catch (e: Exception) {
            threw = e.toString()
        }
        @Expect(threw, "")
        @Expect(String.fromUtf8(readToEnd(tee)), "hlt-console-tee\n")
    }

    @TestCase
    func stringWriterOverConsole(): Unit {
        let out = getStdOut()
        var threw = ""
        try {
            let sw = StringWriter(out)
            sw.write("hlt-console-sw\n")
            sw.flush()
        } catch (e: Exception) {
            threw = e.toString()
        }
        @Expect(threw, "")
    }

    @TestCase
    func stderrWrite(): Unit {
        let err = getStdErr()
        var threw = ""
        try {
            err.write("hlt-console-stderr\n".toArray())
            err.flush()
        } catch (e: Exception) {
            threw = e.toString()
        }
        @Expect(threw, "")
    }
}
