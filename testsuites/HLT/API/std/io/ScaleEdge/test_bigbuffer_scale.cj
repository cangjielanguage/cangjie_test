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

const MiBHlt: Int64 = 1048576

func strOfH(b: Array<Byte>): String {
    String.fromUtf8(b)
}

func bytesEqH(a: Array<Byte>, b: Array<Byte>): Bool {
    if (a.size != b.size) {
        return false
    }
    for (i in 0..a.size) {
        if (a[i] != b[i]) {
            return false
        }
    }
    true
}

func lcgBlockH(n: Int64, seed: Int64): Array<Byte> {
    let a = Array<Byte>(n, repeat: 0)
    var s = seed
    for (i in 0..n) {
        s = (s * 1103515245 + 12345) & 0x7FFFFFFF
        a[i] = UInt8(s & 0xFF)
    }
    a
}

@Test
class TestBigBufferScale {
    @TestCase
    func growthTo25MiBAndIntegrity(): Unit {
        let block = lcgBlockH(MiBHlt, 777)
        let bb = ByteBuffer()
        var wrote: Int64 = 0
        while (wrote < 25 * MiBHlt) {
            bb.write(block)
            wrote += MiBHlt
        }
        @Expect(bb.length, 25 * MiBHlt)
        @Expect(bb.capacity >= 25 * MiBHlt, true)
        bb.seek(SeekPosition.Begin(0))
        var ok = true
        for (r in 0..25) {
            let seg = Array<Byte>(MiBHlt, repeat: 0)
            let k = bb.read(seg)
            if (k != MiBHlt || !bytesEqH(seg, block)) {
                ok = false
                break
            }
        }
        @Expect(ok, true)
    }

    @TestCase
    func tailReadAndReadToEndPath(): Unit {
        let block = lcgBlockH(MiBHlt, 777)
        let bb = ByteBuffer()
        for (_ in 0..4) {
            bb.write(block)
        }
        bb.seek(SeekPosition.Begin(4 * MiBHlt - 10))
        let tail = readToEnd(bb)
        @Expect(tail.size, 10)
        var ok = tail[0] == block[MiBHlt - 10] && tail[9] == block[MiBHlt - 1]
        @Expect(ok, true)
        bb.seek(SeekPosition.Begin(0))
        let all = readToEnd(bb)
        @Expect(all.size, 4 * MiBHlt)
    }

    @TestCase
    func copyAtSafeScale8MiB(): Unit {
        let block = lcgBlockH(MiBHlt, 777)
        let src = ByteBuffer()
        for (_ in 0..8) {
            src.write(block)
        }
        src.seek(SeekPosition.Begin(0))
        let dst = ByteBuffer()
        let n = copy(src, to: dst)
        @Expect(n, 8 * MiBHlt)
        dst.seek(SeekPosition.Begin(0))
        var ok = true
        for (r in 0..8) {
            let seg = Array<Byte>(MiBHlt, repeat: 0)
            let k = dst.read(seg)
            if (k != MiBHlt || !bytesEqH(seg, block)) {
                ok = false
                break
            }
        }
        @Expect(ok, true)
    }

    @TestCase
    func capacityRetainedOnShrink(): Unit {
        let block = lcgBlockH(MiBHlt, 777)
        let bb = ByteBuffer()
        for (_ in 0..8) {
            bb.write(block)
        }
        let capBefore = bb.capacity
        @Expect(capBefore >= 8 * MiBHlt, true)
        bb.setLength(0)
        @Expect(bb.capacity, capBefore)
        bb.clear()
        @Expect(bb.capacity, capBefore)
        @Expect(bb.length, 0)
    }

    @TestCase
    func gapWriteAtScale(): Unit {
        let block = lcgBlockH(MiBHlt, 777)
        let bb = ByteBuffer()
        bb.write(block)
        bb.seek(SeekPosition.End(MiBHlt))
        bb.write(block)
        @Expect(bb.length, 3 * MiBHlt)
        bb.seek(SeekPosition.Begin(MiBHlt))
        let gap = Array<Byte>(8, repeat: 0)
        let k = bb.read(gap)
        @Expect(k, 8)
        var ok = gap[0] == 0 && gap[7] == 0
        @Expect(ok, true)
    }

    @TestCase
    func readStringAt4MiB(): Unit {
        let bb = ByteBuffer()
        var ascii = Array<Byte>(MiBHlt, repeat: 0)
        for (i in 0..MiBHlt) {
            ascii[i] = UInt8(97 + i % 26)
        }
        for (_ in 0..4) {
            bb.write(ascii)
        }
        bb.seek(SeekPosition.Begin(0))
        let s = readString(bb)
        @Expect(s.size, 4 * MiBHlt)
        @Expect(s.startsWith(strOfH(ascii)), true)
    }
}
