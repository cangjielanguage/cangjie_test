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
import std.sync.*
import std.time.*

@Test
public class Test_ResolveDeepPorted {

    private static func aLabel(n: Int64): String {
        return String.fromUtf8(Array<Byte>(n, repeat: 0x61u8))
    }

    @TestCase
    func case_deep_forms_passthrough(): Unit {
        let forms = ["m\u{00fc}nchen.invalid", "xn--mnchen-3ya.invalid",
            aLabel(63) + ".invalid", aLabel(64) + ".invalid",
            aLabel(254) + ".invalid"]
        for (f in forms) {
            @Expect(IPAddress.resolve(f).size == 0)
        }
        var parseThrew = false
        try {
            let _ = IPAddress.parse("m\u{00fc}nchen")
        } catch (e: Exception) {
            parseThrew = true
        }
        @Expect(parseThrew)
        parseThrew = false
        try {
            let _ = IPAddress.parse("xn--mnchen-3ya")
        } catch (e: Exception) {
            parseThrew = true
        }
        @Expect(parseThrew)
    }

    @TestCase
    func case_localhost_order_lock(): Unit {
        let r = IPAddress.resolve("localhost")
        @Expect(r.size == 1 || r.size == 2)
        if (r.size == 1) {
            // On WSL there would be only IPv4.
            @Expect(r[0], IPv4Address.parse("127.0.0.1"))
        } else if (r.size == 2) {
            @Expect(r[0], IPv4Address.parse("127.0.0.1"))
            @Expect(r[1], IPv6Address.parse("::1"))
        }
    }

    @TestCase
    func case_concurrent_resolve_canary(): Unit {
        let errCount = AtomicInt64(0)
        let done = SyncCounter(8)
        for (t in 0..8) {
            spawn {
                for (i in 0..50) {
                    try {
                        let r1 = IPAddress.resolve("localhost")
                        let r2 = IPAddress.resolve("127.0.0.1")
                        if (r1.size == 0 || r2.size == 0) {
                            errCount.store(errCount.load() + 1)
                        }
                    } catch (e: Exception) {
                        errCount.store(errCount.load() + 1)
                    }
                }
                done.dec()
            }
        }
        done.waitUntilZero()
        @Expect(errCount.load() == 0)
    }
}
