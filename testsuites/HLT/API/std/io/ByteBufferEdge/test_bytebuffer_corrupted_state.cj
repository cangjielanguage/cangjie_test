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

func mkCorruptedCs(): ByteBuffer {
    let data = Array<Byte>(16, repeat: 65)
    let bb = ByteBuffer(data)
    bb.seek(SeekPosition.End(11))
    bb.write([1u8, 2u8, 3u8])
    bb.clear()
    bb.seek(SeekPosition.Current(11))
    bb.write([1u8, 2u8, 3u8, 4u8])
    let _ = bb.read(Array<Byte>(4, repeat: 0))
    bb.setLength(34)
    bb
}

func isWrittenByteCs(b: UInt8): Bool {
    b == 65 || b == 1 || b == 2 || b == 3 || b == 4
}

func allWrittenCs(b: Array<Byte>, k: Int64): Bool {
    var ok = true
    for (i in 0..k) {
        if (!isWrittenByteCs(b[i])) {
            ok = false
        }
    }
    ok
}

@Test
class TestByteBufferCorruptedState {
    @TestCase
    func redCorruptedReadMustBeDetected(): Unit {
        let bb = mkCorruptedCs()
        let buf = Array<Byte>(8, repeat: 0)
        var threw = false
        var fabricated = false
        try {
            let k = bb.read(buf)
            if (k > 0 && !allWrittenCs(buf, k)) {
                fabricated = true
            }
        } catch (e: Exception) {
            threw = true
        }
        @Assert(threw || !fabricated)
    }

    @TestCase
    func redCorruptedReadByteMustNotReturnUnwritten(): Unit {
        let bb = mkCorruptedCs()
        var threw = false
        var unwritten = false
        try {
            let b = bb.readByte()
            if (let Some(v) <- b) {
                if (!isWrittenByteCs(v)) {
                    unwritten = true
                }
            }
        } catch (e: Exception) {
            threw = true
        }
        @Assert(threw || !unwritten)
    }

    @TestCase
    func redCorruptedBisMustBeDetected(): Unit {
        let bis = BufferedInputStream(mkCorruptedCs(), 4)
        let buf = Array<Byte>(4, repeat: 0)
        var threw = false
        var fabricated = false
        try {
            let k = bis.read(buf)
            if (k > 0 && !allWrittenCs(buf, k)) {
                fabricated = true
            }
        } catch (e: Exception) {
            threw = true
        }
        @Assert(threw || !fabricated)
    }

    @TestCase
    func redCorruptedChainedMustBeDetected(): Unit {
        let ch = ChainedInputStream([mkCorruptedCs(), ByteBuffer("healthy".toArray())])
        let buf = Array<Byte>(4, repeat: 0)
        var threw = false
        var fabricated = false
        try {
            let k = ch.read(buf)
            if (k > 0 && !allWrittenCs(buf, k)) {
                fabricated = true
            }
        } catch (e: Exception) {
            threw = true
        }
        @Assert(threw || !fabricated)
    }

    @TestCase
    func corruptedToolPathsDetect(): Unit {
        let bb1 = mkCorruptedCs()
        var d1 = false
        try {
            let _ = readToEnd(bb1)
        } catch (e: Exception) {
            d1 = true
        }
        @Expect(d1, true)

        let bb2 = mkCorruptedCs()
        var d2 = false
        try {
            let _ = readString(bb2)
        } catch (e: Exception) {
            d2 = true
        }
        @Expect(d2, true)

        let bb3 = mkCorruptedCs()
        var d3 = false
        try {
            let _ = bb3.bytes()
        } catch (e: Exception) {
            d3 = true
        }
        @Expect(d3, true)
    }

    @TestCase
    func corruptedClonePropagates(): Unit {
        let c = mkCorruptedCs().clone()
        @Expect(c.length, 34)
        @Expect(c.position, 15)
        @Expect(c.remainLength, 19)
    }

    @TestCase
    func corruptedSetlenShrinkHealsPin(): Unit {
        let bb = mkCorruptedCs()
        bb.setLength(10)
        @Assert(bb.length == 10 && bb.position == 10 && bb.remainLength == 0)
    }
}
