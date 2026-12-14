/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// (host_win)EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// (host_win)RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args

import std.io.*
import std.fs.*
import std.env.*
import std.sync.*
import std.time.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

class DevProbeBox {
    var v = ""
    var done = AtomicInt64(0)
}

@Test
class TestIoR27DosDeviceFace {
    func devOpen(path: String, mode: Int64, sec: Int64): String {
        let res = DevProbeBox()
        spawn {
            var s = "UNSET"
            try {
                var f: File
                if (mode == 0) {
                    f = File(path, OpenMode.Read)
                } else if (mode == 1) {
                    f = File(path, Append)
                } else {
                    f = File(path, OpenMode.ReadWrite)
                }
                let ln = f.length
                let pos = f.position
                s = "OPEN-OK len=${ln} pos=${pos}"
                f.close()
            } catch (e: Exception) {
                s = "OPEN-THROW|${e.message}"
            }
            res.v = s
            res.done.fetchAdd(1)
        }
        let dl = DateTime.now() + Duration.second * sec
        while (res.done.load() == 0 && DateTime.now() < dl) {
            sleep(Duration.millisecond * 50)
        }
        if (res.done.load() == 0) {
            return "HANG"
        }
        return res.v
    }

    @TestCase
    func nulReadOpenIsDeviceWithZeroLength(): Unit {
        let r = devOpen("NUL", 0, 8)
        @Expect(r.startsWith("OPEN-OK"), true)
        @Expect(r.contains("len=0"), true)
    }

    @TestCase
    func nulAppendWriteCycleGoesToVoid(): Unit {
        var threw = false
        try {
            let w = File("NUL", Append)
            w.write("r27-hlt-nul-payload\n".toArray())
            w.flush()
            w.close()
        } catch (e: Exception) {
            threw = true
        }
        @Expect(threw, false)
    }

    @TestCase
    func fsExistsCannotDistinguishNulDevice(): Unit {
        @Expect(exists("NUL"), true)
    }

    @TestCase
    func nulWithExtensionResolvedAsLiteralPathNoHang(): Unit {
        let r = devOpen("NUL.txt", 0, 8)
        @Expect(r != "HANG", true)
    }

    @TestCase
    func com1OpenFailFastNoHang(): Unit {
        let r = devOpen("COM1", 0, 8)
        @Expect(r != "HANG", true)
    }

    @TestCase
    func conOpenFailFastNoHang(): Unit {
        let r = devOpen("CON", 0, 8)
        @Expect(r != "HANG", true)
    }

    @TestCase
    func nulDevicePathIndependentWithDirectoryPrefix(): Unit {
        let r = devOpen("${getTempDirectory()}\\NUL", 0, 8)
        @Expect(r.startsWith("OPEN-OK"), true)
    }
}
