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


class SweepWriterMd <: OutputStream {
    let throwAtCall: Int64
    public var calls: Int64 = 0
    public var delivered: ArrayList<Byte>
    init(throwAtCall: Int64) {
        this.throwAtCall = throwAtCall
        this.delivered = ArrayList<Byte>()
    }
    public func write(buffer: Array<Byte>): Unit {
        calls += 1
        if (calls == throwAtCall) {
            throw IOException("md-boom")
        }
        for (x in buffer) {
            delivered.add(x)
        }
    }
    public func flush(): Unit {}
}

@Test
class TestMultiDoubleSweep {
    @TestCase
    func doubleSweepMatrix(): Unit {
        var ok = true
        for (p in 1..=3) {
            for (k in 1..=6) {
                let t1 = ByteBuffer()
                let t3 = ByteBuffer()
                let w2 = SweepWriterMd(k)
                var multi: MultiOutputStream<OutputStream>
                if (p == 1) {
                    multi = MultiOutputStream([w2, t1, t3])
                } else if (p == 2) {
                    multi = MultiOutputStream([t1, w2, t3])
                } else {
                    multi = MultiOutputStream([t1, t3, w2])
                }
                var threwAt = 0
                var msg = ""
                for (i in 1..=6) {
                    var t = false
                    try {
                        multi.write([UInt8(64 + i)])
                    } catch (e: IOException) {
                        t = true
                        msg = e.message
                    }
                    if (t) {
                        threwAt = i
                        break
                    }
                }
                if (threwAt != k || msg != "md-boom") {
                    ok = false
                }
                let expectT1 = if (p > 1) { k } else { k - 1 }
                let expectT3 = if (p > 2) { k } else { k - 1 }
                if (t1.bytes().size != expectT1 || t3.bytes().size != expectT3 ||
                    w2.delivered.toArray().size != k - 1) {
                    ok = false
                }
            }
        }
        @Expect(ok, true)
    }
}
