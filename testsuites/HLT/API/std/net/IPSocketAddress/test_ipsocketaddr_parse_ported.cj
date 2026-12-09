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
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class Test_IPSockAddrParsePorted {

    @TestCase
    func case_valid_forms(): Unit {
        let valid = ["77.88.21.11:80", "[2a02:6b8:0:1::1]:53", "[fe80::1%1]:22",
            "[::]:0", "1.2.3.4:0", "255.255.255.255:65535", "[::ffff:127.0.0.1]:22"]
        for (s in valid) {
            let a = IPSocketAddress.parse(s)
            @Expect(IPSocketAddress.tryParse(s) == Some(a))
        }
        @Expect(IPSocketAddress.parse("1.2.3.4:0080").port == 80)
        @Expect(IPSocketAddress.parse("1.2.3.4:000000000000000080").port == 80)
        for (s in valid) {
            let a = IPSocketAddress.parse(s)
            @Expect(IPSocketAddress.tryParse(a.toString()) == Some(a))
        }
    }

    @TestCase
    func case_invalid_forms_throw(): Unit {
        let bad = ["127.0.0.1", "127.0.0.1:", "[127.0.0.1]:22", "127.0.0.1:123456",
            "127.0.0.1:123456789", "1.2.3.4:-0", "1.2.3.4:+80", "[::1]:", "[::1",
            "[::1]x", "[fe80::1%eth1]:22", "[2001:db8::1]:-1", "77.88.21.11:80x",
            "1.2.3.4:0x10x", "1.2.3.4:0x", "1.2.3.4:0x10000"]
        for (s in bad) {
            var threw = false
            try {
                let _ = IPSocketAddress.parse(s)
            } catch (e: Exception) {
                threw = true
            }
            @Expect(threw)
        }
    }

    @TestCase
    func case_port_plain_decimal_only(): Unit {
        let literalPorts = ["1.2.3.4:0x10", "1.2.3.4:0X10", "[::1]:0x10",
            "[fe80::1%1]:0x10", "1.2.3.4:0b10000", "1.2.3.4:1_0", "1.2.3.4:1_0_0",
            "1.2.3.4:0x00010", "1.2.3.4:0x8000", "1.2.3.4:0xffff"]
        for (s in literalPorts) {
            var threw = false
            var none = false
            try {
                let r = IPSocketAddress.tryParse(s)
                none = r.isNone()
            } catch (e: Exception) {
                threw = true
            }
            @Expect(!threw)
            @Expect(none)
        }
    }

    @TestCase
    func case_zone_address_equality(): Unit {
        let z1 = IPSocketAddress.tryParse("[::1%1]:80")
        let z2 = IPSocketAddress.tryParse("[::1]:80")
        @Expect(z1.isSome())
        @Expect(z2.isSome())
        @Expect(z1.getOrThrow() != z2.getOrThrow())
        @Expect(z1.getOrThrow().address != z2.getOrThrow().address)
        @Expect(IPSocketAddress.tryParse(z1.getOrThrow().toString()) == z1)
    }
}
