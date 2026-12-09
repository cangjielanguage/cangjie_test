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
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

class SweepDst17 <: OutputStream {
    var content = ArrayList<Byte>()
    var calls = ArrayList<Int64>()
    public func write(buffer: Array<Byte>): Unit {
        calls.add(buffer.size)
        for (b in buffer) {
            content.add(b)
        }
    }
    public func flush(): Unit {}
}

class BosModel17 {
    let cap: Int64
    var buf = ArrayList<Byte>()
    var calls = ArrayList<Int64>()
    var content = ArrayList<Byte>()
    init(cap: Int64) {
        this.cap = cap
    }
    func flushBuffer() {
        if (buf.size > 0) {
            calls.add(buf.size)
            for (b in buf) {
                content.add(b)
            }
            buf.clear()
        }
    }
    func write(seg: Array<Byte>) {
        let k = seg.size
        if (k >= cap) {
            flushBuffer()
            calls.add(k)
            for (b in seg) {
                content.add(b)
            }
        } else {
            if (buf.size + k > cap) {
                flushBuffer()
            }
            for (b in seg) {
                buf.add(b)
            }
            if (buf.size >= cap) {
                flushBuffer()
            }
        }
    }
    func flush() {
        flushBuffer()
    }
}

func seg17(vals: Array<UInt8>): Array<Byte> {
    var acc = ArrayList<Byte>()
    for (v in vals) {
        acc.add(v)
    }
    acc.toArray()
}

func listStr17(acc: ArrayList<Byte>): String {
    var sb = ""
    for (b in acc) {
        sb += "${b},"
    }
    "[${sb}]"
}

func intListStr17(acc: ArrayList<Int64>): String {
    var sb = ""
    for (c in acc) {
        sb += "${c},"
    }
    "[${sb}]"
}

func runSweep17(name: String, cap: Int64, segs: Array<Array<Byte>>, flushMid: Bool, flushEnd: Bool): Bool {
    let model = BosModel17(cap)
    let dst = SweepDst17()
    let out = BufferedOutputStream(dst, cap)
    var mid = false
    for (seg in segs) {
        model.write(seg)
        out.write(seg)
        if (flushMid && !mid) {
            model.flush()
            out.flush()
            mid = true
        }
    }
    if (flushEnd) {
        model.flush()
        out.flush()
    }
    return listStr17(model.content) == listStr17(dst.content) && intListStr17(model.calls) == intListStr17(dst.calls)
}

@Test
class TestBosOracleSweep {
    let PA: Array<Array<UInt8>> = [[1], [2], [3], [4], [5]]
    let PB: Array<Array<UInt8>> = [[1, 2, 3], [9]]
    let PC: Array<Array<UInt8>> = [[1, 2], [3, 4], [5, 6]]
    let PD: Array<Array<UInt8>> = [[1, 2, 3], [4], [5]]
    let PG: Array<Array<UInt8>> = [[1, 2], [3, 4, 5, 6, 7, 8]]
    let PH: Array<Array<UInt8>> = [[1, 2, 3, 4], [5, 6, 7, 8, 9, 10]]

    @TestCase
    func sweepPaIssue23ShapeAllCaps(): Unit {
        for (cap in [1, 2, 3, 4, 5, 8]) {
            @Expect(runSweep17("pa", cap, PA, false, true), true)
        }
    }

    @TestCase
    func sweepPbPcPdAllCaps(): Unit {
        for (cap in [1, 2, 3, 4, 5, 8]) {
            @Expect(runSweep17("pb", cap, PB, false, true), true)
            @Expect(runSweep17("pc", cap, PC, false, true), true)
            @Expect(runSweep17("pd", cap, PD, false, true), true)
        }
    }

    @TestCase
    func sweepPgPhAllCaps(): Unit {
        for (cap in [1, 2, 3, 4, 5, 8]) {
            @Expect(runSweep17("pg", cap, PG, false, true), true)
            @Expect(runSweep17("ph", cap, PH, false, true), true)
        }
    }

    @TestCase
    func sweepPaFlushMidAllCaps(): Unit {
        for (cap in [1, 2, 3, 4, 5, 8]) {
            @Expect(runSweep17("pa-flushmid", cap, PA, true, true), true)
        }
    }

    @TestCase
    func writeByteBatchingMatchesWriteOne(): Unit {
        for (cap in [1, 2, 3]) {
            let model = BosModel17(cap)
            let dst = SweepDst17()
            let out = BufferedOutputStream(dst, cap)
            var i: UInt8 = 1
            while (i <= 5) {
                model.write([i])
                out.writeByte(i)
                i += 1
            }
            model.flush()
            out.flush()
            @Expect(listStr17(model.content) == listStr17(dst.content), true)
            @Expect(intListStr17(model.calls) == intListStr17(dst.calls), true)
        }
    }
}
