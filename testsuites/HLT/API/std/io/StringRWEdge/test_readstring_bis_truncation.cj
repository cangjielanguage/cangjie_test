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

func strOfR5(b: Array<Byte>): String {
    String.fromUtf8(b)
}

func buildPayloadR5(): Array<Byte> {
    var acc = ArrayList<Byte>()
    for (i in 0..4095) {
        acc.add(97)
    }
    for (x in [0xE4u8, 0xBDu8, 0xA0u8]) {
        acc.add(x)
    }
    for (i in 0..4095) {
        acc.add(98)
    }
    for (x in [0xF0u8, 0x9Fu8, 0x98u8, 0x80u8]) {
        acc.add(x)
    }
    acc.add(99)
    acc.toArray()
}

@Test
class TestReadStringPartiallyConsumedBis {
    @TestCase
    func redReadStringShouldReturnAllRemaining(): Unit {
        let payload = buildPayloadR5()
        let bis = BufferedInputStream(ByteBuffer(payload), 4096)
        let _ = bis.readByte()
        let _ = bis.readByte()
        let got = readString(bis)
        @Expect(got, strOfR5(payload.slice(2, payload.size - 2)))
        @Expect(got.size, 8196)
    }

    @TestCase
    func freshBisReadStringExact(): Unit {
        let payload = buildPayloadR5()
        let bis = BufferedInputStream(ByteBuffer(payload), 4096)
        @Expect(readString(bis), strOfR5(payload))
    }

    @TestCase
    func tinyCapBisReadStringExact(): Unit {
        let payload = buildPayloadR5()
        let bis = BufferedInputStream(ByteBuffer(payload), 3)
        @Expect(readString(bis), strOfR5(payload))
    }

    @TestCase
    func seekToStraddleThenReadStringExact(): Unit {
        let payload = buildPayloadR5()
        let bis = BufferedInputStream(ByteBuffer(payload), 4096)
        bis.seek(SeekPosition.Begin(4095))
        let got = readString(bis)
        @Expect(got, strOfR5(payload.slice(4095, payload.size - 4095)))
    }

    @TestCase
    func preseekedUnderlyingExact(): Unit {
        let payload = buildPayloadR5()
        let src = ByteBuffer(payload)
        src.seek(SeekPosition.Begin(4090))
        let bis = BufferedInputStream(src, 4096)
        @Expect(readString(bis), strOfR5(payload.slice(4090, payload.size - 4090)))
    }

    @TestCase
    func emojiThousandThroughTinyCap(): Unit {
        var emoji = ArrayList<Byte>()
        for (_ in 0..1000) {
            for (x in [0xF0u8, 0x9Fu8, 0x98u8, 0x80u8]) {
                emoji.add(x)
            }
        }
        let arr = emoji.toArray()
        let bis = BufferedInputStream(ByteBuffer(arr), 3)
        @Expect(readString(bis), strOfR5(arr))
    }
}
