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

import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

enum Color {
    Red | Green
}

func colorEq(a: Color, b: Color): Bool {
    match (a) {
        case Red => match (b) { case Red => true case _ => false }
        case Green => match (b) { case Green => true case _ => false }
    }
}

class MyEnumKey <: Hashable & Equatable<MyEnumKey> {
    let c: Color
    init(c: Color) {
        this.c = c
    }
    public func hashCode(): Int64 {
        if (colorEq(this.c, Color.Red)) { 1 } else { 2 }
    }
    public operator func ==(that: MyEnumKey): Bool {
        colorEq(this.c, that.c)
    }
}

@Test
class TestCollectionElemTypes {
    @TestCase
    func int8FullDomainKeys(): Unit {
        let hm = HashMap<Int8, Int64>()
        var i8: Int8 = -128
        var ok = true
        var cnt = 0
        while (true) {
            hm.add(i8, Int64(i8))
            if (hm.get(i8).getOrThrow() != Int64(i8)) { ok = false }
            cnt += 1
            if (i8 == 127) { break }
            i8 += 1
        }
        var iter = 0
        for (kv in hm) { iter += 1 }
        @Expect(ok, true)
        @Expect(cnt, 256)
        @Expect(hm.size, 256)
        @Expect(iter, 256)
    }

    @TestCase
    func int16Int32ExtremeKeys(): Unit {
        let hm16 = HashMap<Int16, Int64>()
        hm16.add(-32768, -32768)
        hm16.add(32767, 32767)
        hm16.add(0, 0)
        hm16.add(-1, -1)
        @Expect(hm16.size, 4)
        @Expect(hm16.get(-32768).getOrThrow(), -32768)
        @Expect(hm16.get(32767).getOrThrow(), 32767)
        let hm32 = HashMap<Int32, Int64>()
        hm32.add(-2147483648, -2147483648)
        hm32.add(2147483647, 2147483647)
        @Expect(hm32.size, 2)
        @Expect(hm32.get(-2147483648).getOrThrow(), -2147483648)
    }

    @TestCase
    func uintExtremesKeys(): Unit {
        let hmu8 = HashMap<UInt8, Int64>()
        hmu8.add(0, 0)
        hmu8.add(255, 255)
        @Expect(hmu8.size, 2)
        @Expect(hmu8.get(255).getOrThrow(), 255)
        let hmu64 = HashMap<UInt64, Int64>()
        hmu64.add(UInt64.Max, 1)
        hmu64.add(0, 2)
        @Expect(hmu64.size, 2)
        @Expect(hmu64.get(UInt64.Max).getOrThrow(), 1)
        let tmu64 = TreeMap<UInt64, Int64>()
        tmu64.add(UInt64.Max, 1)
        tmu64.add(0, 2)
        tmu64.add(5, 3)
        @Expect(tmu64.first.getOrThrow()[0], 0)
        @Expect(tmu64.last.getOrThrow()[0], UInt64.Max)
    }

    @TestCase
    func runeKeysCjkEmojiControl(): Unit {
        let hm = HashMap<Rune, Int64>()
        hm.add(r'a', 1)
        hm.add(r'中', 2)
        hm.add(r'🎉', 3)
        hm.add(r'\u{0}', 4)
        @Expect(hm.size, 4)
        @Expect(hm.get(r'中').getOrThrow(), 2)
        @Expect(hm.get(r'🎉').getOrThrow(), 3)
        @Expect(hm.get(r'\u{0}').getOrThrow(), 4)
    }

    @TestCase
    func boolKeysLastWins(): Unit {
        let hm = HashMap<Bool, Int64>()
        hm.add(true, 1)
        hm.add(false, 0)
        hm.add(true, 10)
        @Expect(hm.size, 2)
        @Expect(hm.get(true).getOrThrow(), 10)
        @Expect(hm.get(false).getOrThrow(), 0)
    }

    @TestCase
    func enumWrappedKeyReplaceParity(): Unit {
        let hm = HashMap<MyEnumKey, Int64>()
        hm.add(MyEnumKey(Color.Red), 1)
        hm.add(MyEnumKey(Color.Green), 2)
        hm.add(MyEnumKey(Color.Red), 3)
        @Expect(hm.size, 2)
        @Expect(hm.get(MyEnumKey(Color.Red)).getOrThrow(), 3)
    }

    @TestCase
    func enumListElementsMatchCompare(): Unit {
        let ale = ArrayList<Color>()
        ale.add(Color.Red)
        ale.add(Color.Green)
        ale.add(Color.Red)
        @Expect(ale.size, 3)
        @Expect(colorEq(ale[0], Color.Red), true)
        @Expect(colorEq(ale[1], Color.Green), true)
    }

    @TestCase
    func int64ExtremeMixedKeys(): Unit {
        let hm = HashMap<Int64, Int64>()
        hm.add(Int64.Max, 1)
        hm.add(Int64.Min, 2)
        hm.add(0, 3)
        hm.add(-1, 4)
        hm.add(1, 5)
        @Expect(hm.size, 5)
        @Expect(hm.get(Int64.Max).getOrThrow(), 1)
        @Expect(hm.get(Int64.Min).getOrThrow(), 2)
    }
}
