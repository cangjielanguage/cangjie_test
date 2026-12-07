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
public class Test_IPAddressParseMatrix {

    let v4Bad = [
        "000.000.000.000", "192.168.000.001", "016.016.016.016", "001.000.008.016",
        "01.2.3.40", "1.02.3.40", "1.2.03.40", "1.2.3.040", "127.001.002.003",
        "123.000.000.000", "0123.0.0.1",
        "-0.0.0.0", "0.-1.0.0", "0.0.-2.0", "0.0.0.-3",
        "42.42.42.-0", "42.42.42.+0", "42.42.42.-42", "+1.+2.+3.4",
        "257.0.0.0", "192.168.0.999", "127.0.0.256",
        "127.0.1", "42.42.42.42.42", "42.42.42", "42.42", "42",
        "42..42.42.42", "42.42.42.42.", "42.42.42.42...", ".42.42.42.42",
        "...42.42.42.42", "1.2..4", "016.016.016", "016.016", "016", "000",
        ".", "bogus", "bogus.com", "1000", "1000000000000000", "192.168.0.1.com",
        "0x0a.0x0a.0x0a.0x0a", "0xa.0x0a.0x0a.0x0a", "0x0a.0x0a", "0x0a",
        "1.2.3.4e0", "1.2.3.4::", "1.a.2.3",
        "0000.000.000.000", "12345.67899.-54321.-98765", "127.0.0.1/24", ""
    ]

    let v6Bad = [
        "9:8:7:6:5:4:3::2:1", "10:9:8:7:6:5:4:3:2:1", "::8:7:6:5:4:3:2:1",
        "8:7:6:5:4:3:2:1::", "10:9:8:7:6:5:4:3:42.42.42.42",
        "3ffe:0:0:0:0:0:0:0:1", "7:6:5:4:3:2:1",
        "9:8:7:6:5:4:3:42.42.42.42", "7:6:5:4:3:42.42.42.42",
        "1:2:3:4::5:6:7:8",
        "3ffe::1::1", "1::2::3::4:5", "2001::db:::1", "3ffe::1::", "::3ffe::1",
        ":3ffe::1::1", "3ffe::1::1:", ":3ffe::1::1:", ":::", "2001:db8:::1",
        ":2001:db8::1", ":1:2:3:4:5:6:7", ":1:2:3:4:5:6:", ":6:5:4:3:2:1::",
        "2001:db8::1:", "1:2:3:4:5:6:7:", "::1.2.3.4:", "::7:6:5:4:3:2:",
        "3ffe::1.net", "3ffe::127.0.1", "::1.2.3", "::1.2.3.4.5", "3ffe::1.1.1.net",
        "3ffe::goog", "3ffe::-0", "3ffe::+0", "3ffe::-1", "1.2.3.4::", "1234:axy::b",
        "::00000", "3ffe::10000", "02001:db8::", "2001:888888::1",
        "0:0:0:0:000000:ffff:127.1.2.3", "0:0:0:0:00000:ffff:127.1.2.3",
        "a1:a2:a3:a4::b1:b2:b3:b4", "::1/24", "::1%scope/24", "::1%", "::1%scope%",
        ":", ":1", "FEDC:9878", ""
    ]

    let v6Canonical = [
        ("0000::0000", "::"),
        ("000::c0a8:0001", "::c0a8:1"),
        ("::ffff:7f01:0203", "::ffff:127.1.2.3"),
        ("2001:4860:0000:2001:0000:0000:0000:0068", "2001:4860:0:2001::68"),
        ("0:0:0:0:0000:ffff:127.1.2.3", "::ffff:127.1.2.3"),
        ("0:0:0:0::ffff:127.1.2.3", "::ffff:127.1.2.3")
    ]

    @TestCase[s in v4Bad]
    func case_v4_invalid(s: String): Unit {
        @Expect(IPAddress.tryParse(s).isNone())
        var threw = false
        try {
            let _ = IPAddress.parse(s)
        } catch (e: Exception) {
            threw = true
        }
        @Expect(threw)
    }

    @TestCase[s in v6Bad]
    func case_v6_invalid(s: String): Unit {
        @Expect(IPAddress.tryParse(s).isNone())
        var threw = false
        try {
            let _ = IPAddress.parse(s)
        } catch (e: Exception) {
            threw = true
        }
        @Expect(threw)
    }

    @TestCase[p in v6Canonical]
    func case_v6_canonical(p: (String, String)): Unit {
        let (raw, canon) = p
        let a = IPAddress.parse(raw)
        @Expect(a == IPAddress.parse(canon))
        @Expect(a.toString() == canon)
    }

    @TestCase
    func case_v4_mapped_type(): Unit {
        let a = IPAddress.parse("::ffff:127.1.2.3")
        @Expect(a.isIPv6())
        @Expect(!a.isIPv4())
        let v6 = a as IPv6Address
        @Expect(v6.isSome())
        @Expect(v6.getOrThrow().isIPv4Mapped())
        let mapped = v6.getOrThrow().toIPv4()
        @Expect(mapped.isSome())
        @Expect(mapped.getOrThrow() == IPv4Address.parse("127.1.2.3"))
        @Expect(a == IPAddress.parse("0:0:0:0:0000:ffff:127.1.2.3"))
        @Expect(IPAddress.tryParse("::ffff:0:0").isSome())
        @Expect(IPAddress.tryParse("::ffff:255.255.255.255").isSome())
        @Expect(IPAddress.parse("0:0:0:0:0:ffff:1.2.3.4").toString() == "::ffff:1.2.3.4")
    }

    @TestCase
    func case_numeric_zone(): Unit {
        let a = IPAddress.tryParse("fe80::1%1")
        @Expect(a.isSome())
        @Expect(a.getOrThrow().toString() == "fe80::1%1")
        let v6 = a.getOrThrow() as IPv6Address
        @Expect(v6.isSome())
        @Expect(v6.getOrThrow().scopeId == Some(1))
        @Expect(IPAddress.tryParse("fe80::1%eth1").isNone())
        @Expect(IPAddress.tryParse("fe80::1%lo0").isNone())
    }

    @TestCase
    func case_v4_valid(): Unit {
        @Expect(IPAddress.parse("127.0.1.2").toString() == "127.0.1.2")
        @Expect(IPAddress.parse("127.0.0.1") == IPv4Address(127, 0, 0, 1))
        @Expect(IPAddress.parse("0.0.0.0").toString() == "0.0.0.0")
        @Expect(IPAddress.tryParse("127.0.1.2").getOrThrow().getAddressBytes()[0] == 127)
    }
}
