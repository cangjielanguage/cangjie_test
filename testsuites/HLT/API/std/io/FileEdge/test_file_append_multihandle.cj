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
import std.fs.*
import std.collection.*
import std.env.*
import std.sync.*
import std.time.*
import std.unittest.*
import std.unittest.testmacro.*

func strOfFm(b: Array<Byte>): String {
    String.fromUtf8(b)
}

func tmpFm(name: String): String {
    "${getTempDirectory().join("cjhunt_hlt_fm_${name}")}"
}

func resetFm(p: String): Unit {
    let f = File(p, OpenMode.Write)
    f.close()
}

func drainFileFm(f: File): String {
    var acc = ArrayList<Byte>()
    while (true) {
        let buf = Array<Byte>(32, repeat: 0)
        let k = f.read(buf)
        if (k == 0) {
            break
        }
        for (i in 0..k) {
            acc.add(buf[i])
        }
    }
    strOfFm(acc.toArray())
}

@When[os == "Windows"]
@Test
class TestFileAppendMultiHandle {
    @TestCase
    func pinAppendMultiHandlePerCursorOverwrite(): Unit {
        let p = tmpFm("oappend.txt")
        resetFm(p)
        let a1 = File(p, Append)
        let a2 = File(p, Append)
        for (_ in 0..10) {
            a1.write("aaaa".toArray())
            a1.flush()
            a2.write("bbbb".toArray())
            a2.flush()
        }
        @Expect(a1.length, 40)
        a1.close()
        a2.close()
        let fr = File(p, OpenMode.Read)
        let content = drainFileFm(fr)
        fr.close()
        var expect40 = ""
        for (_ in 0..10) {
            expect40 += "bbbb"
        }
        @Expect(content, expect40)
        resetFm(p)
        let _ = removeIfExists(p)
    }

    @TestCase
    func appendSingleHandleGrows(): Unit {
        let p = tmpFm("single.txt")
        resetFm(p)
        let f = File(p, Append)
        f.write("first".toArray())
        @Expect(f.length, 5)
        f.write("+second".toArray())
        @Expect(f.length, 12)
        f.close()
        let fr = File(p, OpenMode.Read)
        @Expect(drainFileFm(fr), "first+second")
        fr.close()
        let _ = removeIfExists(p)
    }

    @TestCase
    func multiFdVisibilityAfterFlush(): Unit {
        let p = tmpFm("vis.txt")
        resetFm(p)
        let w = File(p, OpenMode.Write)
        w.write("AAA".toArray())
        w.flush()
        let r = File(p, OpenMode.Read)
        @Expect(drainFileFm(r), "AAA")
        w.write("BBB".toArray())
        w.flush()
        @Expect(drainFileFm(r), "BBB")
        r.close()
        w.close()
        let _ = removeIfExists(p)
    }

    @TestCase
    func readerCursorIndependentSeesGrowth(): Unit {
        let p = tmpFm("cur.txt")
        resetFm(p)
        let w = File(p, OpenMode.Write)
        w.write("0123456789".toArray())
        w.flush()
        let r = File(p, OpenMode.Read)
        let _ = r.read(Array<Byte>(4, repeat: 0))
        w.write("XY".toArray())
        w.flush()
        @Expect(r.position, 4)
        @Expect(r.length, 12)
        @Expect(drainFileFm(r), "456789XY")
        r.close()
        w.close()
        let _ = removeIfExists(p)
    }

    @TestCase
    func readerFollowsWriterMonotonic(): Unit {
        let p = tmpFm("rfw.txt")
        resetFm(p)
        let w = File(p, OpenMode.Write)
        let done = AtomicBool(false)
        spawn {
            for (_ in 0..20) {
                w.write("abcdefgh".toArray())
                w.flush()
                sleep(Duration.millisecond * 3)
            }
            done.store(true)
        }
        let r = File(p, OpenMode.Read)
        var last: Int64 = -1
        var monotonic = true
        var polls = 0
        let deadline = DateTime.now() + Duration.second * 20
        while (!done.load() && DateTime.now() < deadline) {
            let cur = r.length
            polls += 1
            if (last >= 0 && cur < last) {
                monotonic = false
            }
            last = cur
            let _ = r.read(Array<Byte>(16, repeat: 0))
            sleep(Duration.millisecond * 2)
        }
        @Expect(monotonic, true)
        @Assert(polls > 0)
        r.close()
        w.close()
        let _ = removeIfExists(p)
    }

    @TestCase
    func secondWriteOpenTruncates(): Unit {
        let p = tmpFm("dopen.txt")
        resetFm(p)
        let w1 = File(p, OpenMode.Write)
        w1.write("AAAA".toArray())
        let w2 = File(p, OpenMode.Write)
        @Expect(w1.length, 0)
        w1.write("CCCC".toArray())
        w2.write("bb".toArray())
        w1.flush()
        w2.flush()
        @Expect(w1.length, w2.length)
        w1.close()
        w2.close()
        let _ = removeIfExists(p)
    }

    @TestCase
    func deleteRenameWhileOpenHandleSurvives(): Unit {
        let p = tmpFm("del.txt")
        resetFm(p)
        let w = File(p, OpenMode.Write)
        w.write("KEEP".toArray())
        w.close()
        let r = File(p, OpenMode.Read)
        let renamed = "${getTempDirectory().join("cjhunt_hlt_fm_renamed.txt")}"
        try {
            rename(p, to: renamed)
        } catch (e: Exception) {
        }
        try {
            remove(renamed)
        } catch (e: Exception) {
        }
        try {
            remove(p)
        } catch (e: Exception) {
        }
        var stillOk = true
        try {
            let _ = drainFileFm(r)
        } catch (e: Exception) {
            stillOk = false
        }
        @Expect(stillOk, true)
        r.close()
        let _ = removeIfExists(p)
        let _ = removeIfExists(renamed)
    }
}
