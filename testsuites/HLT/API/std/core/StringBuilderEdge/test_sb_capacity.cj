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

func probeSb(body: () -> Unit): String {
    try {
        body()
        return "NO-THROW"
    } catch (e: IllegalArgumentException) {
        return "IAE:${e.message}"
    } catch (e: Exception) {
        return "EX:${e.message}"
    } catch (e: Error) {
        return "ERR ${e}"
    }
}

@Test
class TestSbCapacity {
    @TestCase
    func initCapacityBounds(): Unit {
        @Expect(probeSb({ => let _ = StringBuilder(0) }).startsWith("IAE:"), true)
        @Expect(probeSb({ => let _ = StringBuilder(-128) }).startsWith("IAE:"), true)
        let c1 = StringBuilder(1)
        @Expect(c1.capacity >= 1, true)
        @Expect(c1.size, 0)
    }

    @TestCase
    func initRuneRepeatNegativeThrows(): Unit {
        @Expect(probeSb({ => let _ = StringBuilder(r'a', -1) }).startsWith("IAE:"), true)
    }

    @TestCase
    func reserveSemantics(): Unit {
        let c2 = StringBuilder(16)
        c2.reserve(4)
        @Expect(c2.size, 0)
        @Expect(c2.toString(), "")
        @Expect(probeSb({ => let _ = StringBuilder().reserve(-1) }), "NO-THROW")
        @Expect(probeSb({ => let _ = StringBuilder().reserve(9223372036854775807) }).contains("OutOfMemoryError"), true)
    }

    @TestCase
    func resetCapacityValidation(): Unit {
        @Expect(probeSb({ => let _ = StringBuilder().reset(capacity: Some(-1)) }).startsWith("IAE:"), true)
        @Expect(probeSb({ => let _ = StringBuilder().reset(capacity: Some(0)) }).startsWith("IAE:"), true)
        let sb = StringBuilder("keep")
        sb.reset(capacity: None)
        @Expect(sb.toString(), "")
        sb.append("again")
        sb.reset(capacity: Some(64))
        @Expect(sb.toString(), "")
        @Expect(sb.capacity >= 64, true)
    }

    @TestCase
    func fuzzSeedDeterminism(): Unit {
        let sb = StringBuilder("seed")
        var model = "seed"
        let pool: Array<String> = ["a", "hello", "中文测试", "", "x", "0123456789", "mixed中en", "tail"]
        var state: Int64 = 42
        var iter = 0
        while (iter < 2000) {
            state = (state * 1103515245 + 12345) % 2147483648
            let op = state % 10
            state = (state * 1103515245 + 12345) % 2147483648
            let pick = (state % 8 + 8) % 8
            if (op <= 1) {
                let s = pool[pick]
                sb.append(s)
                model = model + s
            } else if (op == 2) {
                let n = state % 1000000 - 500000
                sb.append(n)
                model = model + "${n}"
            } else if (op == 3) {
                let r = [r'a', r'中', r'😀', r'z', r'0'][pick % 5]
                sb.append(r)
                model = model + "${r}"
            } else if (op == 4) {
                let bytes = [[0x41u8], [0xE4u8, 0xB8u8, 0xADu8], [0xF0u8, 0x9Fu8, 0x98u8, 0x80u8], [0xC3u8, 0xA9u8]][pick % 4]
                sb.appendFromUtf8(bytes)
                model = model + String.fromUtf8(bytes)
            } else if (op == 5) {
                sb.reserve(state % 511 + 1)
            } else if (op == 6) {
                sb.reset(capacity: None)
                model = ""
            } else {
                let s = pool[pick]
                sb.append(s)
                sb.append(s)
                model = model + s + s
            }
            @Expect(sb.toString(), model)
            iter += 1
        }
    }
}
