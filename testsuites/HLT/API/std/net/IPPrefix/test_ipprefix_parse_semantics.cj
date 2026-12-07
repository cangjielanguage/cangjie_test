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
public class Test_IPPrefixPortedSemantics {

    let validForms = [
        "192.0.2.0/24", "0.0.0.0/0", "0.0.0.0/32", "::1/128", "cafe:cafe::/64",
        "::/0", "1.2.3.4/00", "1.2.3.4/024", "1.2.3.4/000000024"
    ]

    let badLenForms = [
        "1.2.3.4/0x1", "1.2.3.4/0X1", "1.2.3.4/1_0", "cafe:cafe::/0x1"
    ]

    @TestCase[s in validForms]
    func case_valid_roundtrip(s: String): Unit {
        let pf = IPPrefix.tryParse(s)
        @Expect(pf.isSome())
        let canon = pf.getOrThrow().toString()
        let reparsed = IPPrefix.tryParse(canon)
        @Expect(reparsed.isSome())
        @Expect(reparsed.getOrThrow() == pf.getOrThrow())
    }

    @TestCase
    func case_length_range_roundtrip(): Unit {
        for (i in 0..33) {
            let pf = IPPrefix.parse("0.0.0.0/${i}")
            @Expect(pf.prefixLength == UInt8(i))
        }
        for (i in 0..129) {
            let pf = IPPrefix.parse("::/${i}")
            @Expect(pf.prefixLength == UInt8(i))
        }
    }

    @TestCase
    func case_tryparse_out_of_range_returns_none(): Unit {
        var threw4 = false
        var none4 = false
        try {
            let r = IPPrefix.tryParse("1.2.3.4/33")
            none4 = r.isNone()
        } catch (e: Exception) {
            threw4 = true
        }
        @Expect(!threw4)
        @Expect(none4)

        var threw33 = false
        var none33 = false
        try {
            let r = IPPrefix.tryParse("1.2.3.4/033")
            none33 = r.isNone()
        } catch (e: Exception) {
            threw33 = true
        }
        @Expect(!threw33)
        @Expect(none33)

        var threw6 = false
        var none6 = false
        try {
            let r = IPPrefix.tryParse("cafe:cafe::/129")
            none6 = r.isNone()
        } catch (e: Exception) {
            threw6 = true
        }
        @Expect(!threw6)
        @Expect(none6)
    }

    @TestCase[s in badLenForms]
    func case_hex_underscore_len_rejected(s: String): Unit {
        var threw = false
        var none = false
        try {
            let r = IPPrefix.tryParse(s)
            none = r.isNone()
        } catch (e: Exception) {
            threw = true
        }
        @Expect(!threw)
        @Expect(none)
    }

    @TestCase
    func case_host_bits_normalized(): Unit {
        let host4 = IPPrefix.tryParse("192.168.1.1/24")
        let net4 = IPPrefix.tryParse("192.168.1.0/24")
        @Expect(net4.isSome())
        @Expect(host4.isNone() || host4.getOrThrow() == net4.getOrThrow())

        let host6 = IPPrefix.tryParse("2001:db8::1/32")
        let net6 = IPPrefix.tryParse("2001:db8::/32")
        @Expect(net6.isSome())
        @Expect(host6.isNone() || host6.getOrThrow() == net6.getOrThrow())

        let n1 = IPPrefix.parse("192.0.2.0/24")
        @Expect(IPv4Address.parse("192.0.2.77").getPrefix(24) == n1)
        let v6 = IPPrefix.parse("2001:db8::/32")
        @Expect(IPv6Address.parse("2001:db8::77").getPrefix(32) == v6)
    }

    @TestCase
    func case_structure_and_semantics(): Unit {
        @Expect(IPPrefix.tryParse("1.2.3.4/-1").isNone())
        @Expect(IPPrefix.tryParse("1.2.3.4/").isNone())
        @Expect(IPPrefix.tryParse("1.2.3.4").isNone())
        @Expect(IPPrefix.tryParse("1.2.3.4/pudding").isNone())
        @Expect(IPPrefix.tryParse("1.2.3.4/ 1 ").isNone())
        @Expect(IPPrefix.tryParse("1.2.3.4/24/1").isNone())
        @Expect(IPPrefix.tryParse("1.2.3.4/+1").isNone())
        @Expect(IPPrefix.tryParse("1.2.3.4/1e1").isNone())
        @Expect(IPPrefix.tryParse("1.2.3.4/１").isNone())
        @Expect(IPPrefix.tryParse("1.2.3.4/٤").isNone())
        @Expect(IPPrefix.tryParse("/8").isNone())
        @Expect(IPPrefix.tryParse("").isNone())
        @Expect(IPPrefix.tryParse("192.0.2.0/255.255.255.0").isNone())
        @Expect(IPPrefix.tryParse("192.0.2.0/0.0.0.255").isNone())

        let n1 = IPPrefix.parse("192.0.2.0/24")
        @Expect(n1.netmask().toString() == "255.255.255.0")
        @Expect(n1.hostmask().toString() == "0.0.0.255")
        @Expect(n1.network().toString() == "192.0.2.0")
        @Expect(n1.broadcast().toString() == "192.0.2.255")
        @Expect(n1.masked() == IPPrefix.parse("192.0.2.0/24"))
        @Expect(n1.masked() == n1.masked().masked())
        @Expect(n1.contains(IPAddress.parse("192.0.2.77")))
        @Expect(!n1.contains(IPAddress.parse("192.0.3.1")))

        let sub = IPPrefix.parse("10.0.0.0/30")
        let net = IPPrefix.parse("10.0.0.0/24")
        let other = IPPrefix.parse("10.0.1.0/24")
        @Expect(net.contains(sub))
        @Expect(sub.overlaps(net))
        @Expect(net.overlaps(sub))
        @Expect(!sub.overlaps(other))
        @Expect(!other.contains(sub))

        let v6 = IPPrefix.parse("2001:db8::/32")
        @Expect(v6.netmask().toString() == "ffff:ffff::")
        @Expect(v6.hostmask().toString() == "::ffff:ffff:ffff:ffff:ffff:ffff")
        @Expect(!v6.contains(IPAddress.parse("192.0.2.1")))
    }
}
