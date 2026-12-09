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

class ZmSrcZb16 <: InputStream {
    let data: Array<Byte>
    var pos: Int64 = 0
    let injectAtPos: Int64
    var injected: Bool = false
    init(data: Array<Byte>, injectAtPos: Int64) {
        this.data = data
        this.injectAtPos = injectAtPos
    }
    public func read(buffer: Array<Byte>): Int64 {
        if (pos >= data.size) {
            return 0
        }
        if (!injected && pos >= injectAtPos) {
            injected = true
            return 0
        }
        var take = data.size - pos
        if (take > 2) {
            take = 2
        }
        for (i in 0..take) {
            buffer[i] = data[pos + i]
        }
        pos += take
        return take
    }
}

func drainZb16(s: InputStream): String {
    var acc = ArrayList<Byte>()
    while (true) {
        let buf = Array<Byte>(64, repeat: 0)
        let k = s.read(buf)
        if (k == 0) {
            break
        }
        for (i in 0..k) {
            acc.add(buf[i])
        }
    }
    String.fromUtf8(acc.toArray())
}

@Test
class TestBisZeroStickyEof {
    @TestCase
    func redBisMidZeroNoLoss(): Unit {
        let got = drainZb16(BufferedInputStream(ZmSrcZb16("abc\r\nx\r\n".toArray(), 4), 4096))
        @Expect(got, "abc\r\nx\r\n")
    }

    @TestCase
    func redBisAtStartZeroNoLoss(): Unit {
        let got = drainZb16(BufferedInputStream(ZmSrcZb16("abc\r\nx\r\n".toArray(), 0), 4096))
        @Expect(got, "abc\r\nx\r\n")
    }

    @TestCase
    func redCopyMidZeroNoLoss(): Unit {
        let dst = ByteBuffer()
        let n = copy(ZmSrcZb16("abc\r\nx\r\n".toArray(), 4), to: dst)
        @Expect(n, 8)
        @Expect(String.fromUtf8(readToEnd(dst)), "abc\r\nx\r\n")
    }

    @TestCase
    func greenDirectDrainAfterMidZero(): Unit {
        @Expect(drainZb16(ZmSrcZb16("abc\r\nx\r\n".toArray(), 4)), "abc\r\nx\r\n")
    }
}
