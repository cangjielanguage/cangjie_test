/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 2
// EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args 

import std.net.*
import std.convert.*
import std.random.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class Test_IPPropertySweep {

    @TestCase
    func case_v4_property(): Unit {
        let rng = Random(42)
        let octets: Array<UInt8> = [0, 1, 2, 10, 127, 128, 169, 172, 192, 223, 224, 239, 240, 254, 255]
        for (a in octets) {
            for (b in octets) {
                for (c in octets) {
                    for (d in octets) {
                        let expected = "${a}.${b}.${c}.${d}"
                        let x = IPAddress.tryParse(expected)
                        @Expect(x.isSome())
                        @Expect(x.getOrThrow().toString() == expected)
                        let rt = IPAddress.tryParse(x.getOrThrow().toString())
                        @Expect(rt.isSome())
                        @Expect(rt.getOrThrow() == x.getOrThrow())
                    }
                }
            }
        }
        for (i in 0..2000) {
            let s = "${UInt8(rng.nextInt64() & 0xFF)}.${UInt8(rng.nextInt64() & 0xFF)}.${UInt8(rng.nextInt64() & 0xFF)}.${UInt8(rng.nextInt64() & 0xFF)}"
            let x = IPAddress.tryParse(s)
            @Expect(x.isSome())
            @Expect(x.getOrThrow().toString() == s)
        }
    }

    @TestCase
    func case_v6_property(): Unit {
        let rng = Random(42)
        let octets: Array<UInt8> = [0, 1, 2, 10, 127, 128, 169, 172, 192, 223, 224, 239, 240, 254, 255]
        for (a in octets) {
            for (b in octets) {
                let s = "::ffff:${a}.${b}.0.1"
                let x = IPAddress.tryParse(s)
                @Expect(x.isSome())
                @Expect(x.getOrThrow().toString() == s)
            }
        }
        for (i in 0..2000) {
            let s = "${UInt16(rng.nextInt64() & 0xFFFF).format("x")}:${UInt16(rng.nextInt64() & 0xFFFF).format("x")}:${UInt16(rng.nextInt64() & 0xFFFF).format("x")}:${UInt16(rng.nextInt64() & 0xFFFF).format("x")}:${UInt16(rng.nextInt64() & 0xFFFF).format("x")}:${UInt16(rng.nextInt64() & 0xFFFF).format("x")}:${UInt16(rng.nextInt64() & 0xFFFF).format("x")}:${UInt16(rng.nextInt64() & 0xFFFF).format("x")}"
            let x = IPAddress.tryParse(s)
            @Expect(x.isSome())
            let rt = IPAddress.tryParse(x.getOrThrow().toString())
            @Expect(rt.isSome())
            @Expect(rt.getOrThrow() == x.getOrThrow())
        }
    }

    @TestCase
    func case_mutant_safety(): Unit {
        let rng = Random(42)
        let corpus = ["127.0.0.1", "::1", "2001:db8::1", "1.2.3.4/24", "::ffff:1.2.3.4",
            "[::1]:80", "fe80::1%1", "10.0.0.0/8", "255.255.255.255"]
        let pool: Array<UInt8> = [46, 58, 37, 47, 48, 49, 55, 57, 97, 102, 103, 120, 32, 45, 43, 95, 88]
        for (i in 0..2000) {
            let base = corpus[rng.nextInt64() & 0x7FFFFFFF % Int64(corpus.size)]
            let chars = base.toArray()
            let op = rng.nextInt64() & 0x7FFFFFFF % 3
            let pos = rng.nextInt64() & 0x7FFFFFFF % Int64(chars.size)
            var out: Array<Byte>
            if (op == 0) {
                out = Array<Byte>(chars.size - 1, repeat: 0u8)
                for (k in 0..pos) { out[k] = chars[k] }
                for (k in pos + 1..chars.size) { out[k - 1] = chars[k] }
            } else if (op == 1) {
                out = Array<Byte>(chars.size + 1, repeat: 0u8)
                for (k in 0..pos) { out[k] = chars[k] }
                out[pos] = pool[rng.nextInt64() & 0x7FFFFFFF % Int64(pool.size)]
                for (k in pos + 1..chars.size + 1) { out[k] = chars[k - 1] }
            } else {
                out = Array<Byte>(chars.size, repeat: 0u8)
                for (k in 0..chars.size) { out[k] = chars[k] }
                out[pos] = pool[rng.nextInt64() & 0x7FFFFFFF % Int64(pool.size)]
            }
            let m = String.fromUtf8(out)
            var tryParseThrew = false
            try {
                let _ = IPAddress.tryParse(m)
            } catch (e: Exception) {
                tryParseThrew = true
            }
            @Expect(!tryParseThrew)
            try {
                let _ = IPAddress.parse(m)
            } catch (e: IllegalFormatException) {
            } catch (e: IllegalArgumentException) {
            } catch (e: Exception) {
                @Expect(false)
            }
        }
    }
}
