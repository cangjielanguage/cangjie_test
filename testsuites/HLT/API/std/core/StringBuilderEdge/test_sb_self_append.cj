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

import std.unittest.*
import std.unittest.testmacro.*

func runesOf(s: String): Array<Rune> {
    return s.toRuneArray()
}

@Test
class TestSbSelfAppend {
    @TestCase
    func selfAppendSnapshotSemantics(): Unit {
        let sb = StringBuilder("abc")
        sb.append(sb)
        @Expect(sb.toString(), "abcabc")
        let sb2 = StringBuilder("abc")
        sb2.append(sb2.toString())
        @Expect(sb2.toString(), "abcabc")
        let sb3 = StringBuilder("x")
        sb3.append(sb3)
        sb3.append(sb3)
        @Expect(sb3.toString(), "xxxx")
    }

    @TestCase
    func initFromRuneArrayIsSnapshot(): Unit {
        let runes: Array<Rune> = runesOf("ab")
        let sb = StringBuilder(runes)
        runes[0] = r'X'
        @Expect(sb.toString(), "ab")
    }

    @TestCase
    func appendRuneArrayIsSnapshot(): Unit {
        let sb = StringBuilder("base")
        let runes: Array<Rune> = runesOf("cd")
        sb.append(runes)
        runes[0] = r'Y'
        @Expect(sb.toString(), "basecd")
    }

    @TestCase
    func appendFromUtf8IsSnapshot(): Unit {
        let bytes: Array<UInt8> = "ef".toArray()
        let sb = StringBuilder()
        sb.appendFromUtf8(bytes)
        bytes[0] = 0xFFu8
        @Expect(sb.toString(), "ef")
    }

    @TestCase
    func concatSelfIsIdentity(): Unit {
        let src = [1, 2, 3]
        let it = src.iterator()
        @Expect(it.concat(it).count(), 3)
    }

    @TestCase
    func zipSelfInterleavedOnePair(): Unit {
        let src = [1, 2, 3]
        let it = src.iterator()
        let pc = PairCounter()
        it.zip(it).forEach({ p =>
            pc.pairs += 1
            pc.leftSum += p[0]
        })
        @Expect(pc.pairs, 1)
        @Expect(pc.leftSum, 1)
        @Expect(src.iterator().zip(src.iterator()).count(), 3)
    }
}

class PairCounter {
    var pairs: Int64 = 0
    var leftSum: Int64 = 0
}
