/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// EXEC: %compiler %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// EXEC: %run %run_opt %n.%suffix %run_utest_opt %run_args

import std.net.*
import std.unittest.*
import std.unittest.testmacro.*

// Regression tests for issue #2827: IPv6Address.isGlobalUnicast() must
// classify IPv4-mapped addresses by their embedded IPv4 endpoint
// (RFC 4291 IPv4-mapped addressing) and must not report fc00::/7
// unique-local addresses as globally routable (RFC 4193).
@Test
class TestIPv6IsGlobalUnicastMappedAndULA {
    func gu(s: String): Bool {
        return (IPAddress.parse(s) as IPv6Address).getOrThrow().isGlobalUnicast()
    }

    // IPv4-mapped addresses follow the embedded IPv4 rules.
    @TestCase
    func case_mappedLoopbackNotGlobal(): Unit {
        @Expect(gu("::ffff:127.0.0.1"), false)
    }

    @TestCase
    func case_mappedLinkLocalNotGlobal(): Unit {
        @Expect(gu("::ffff:169.254.169.254"), false)
    }

    @TestCase
    func case_mappedPrivateNotGlobal(): Unit {
        @Expect(gu("::ffff:10.0.0.1"), false)
        @Expect(gu("::ffff:192.168.1.1"), false)
    }

    @TestCase
    func case_mappedUnspecifiedNotGlobal(): Unit {
        @Expect(gu("::ffff:0:0"), false)
    }

    @TestCase
    func case_mappedBroadcastNotGlobal(): Unit {
        @Expect(gu("::ffff:255.255.255.255"), false)
    }

    @TestCase
    func case_mappedPublicStaysGlobal(): Unit {
        // Public embedded IPv4 endpoints stay global unicast.
        @Expect(gu("::ffff:8.8.8.8"), true)
    }

    // fc00::/7 unique-local addresses are not globally routable.
    @TestCase
    func case_ULANotGlobal(): Unit {
        @Expect(gu("fc00::"), false)
        @Expect(gu("fc00::1"), false)
        @Expect(gu("fd00::1"), false)
    }

    // Control group: real global unicast addresses stay true.
    @TestCase
    func case_globalStaysTrue(): Unit {
        @Expect(gu("2606:4700::1111"), true)
        @Expect(gu("2001:250:1006:dff0:4913:2aa5:8075:7c10"), true)
    }

    // Reserved non-globally-routable prefixes (issue #2827 review scope):
    // documentation, discard-only, NAT64, Teredo and 6to4.
    @TestCase
    func case_reservedPrefixesNotGlobal(): Unit {
        @Expect(gu("2001:db8::1"), false)
        @Expect(gu("2001:db8::"), false)
        @Expect(gu("100::1"), false)
        @Expect(gu("64:ff9b::1"), false)
        @Expect(gu("2001::"), false)
        @Expect(gu("2002::"), false)
    }

    // IPv4-compatible (::/96) addresses follow the embedded IPv4 rules.
    @TestCase
    func case_compatibleNotGlobal(): Unit {
        @Expect(gu("::127.0.0.1"), false)
    }

    // CGNAT (RFC 6598) is not globally routable, including through its
    // IPv4-mapped form; boundary neighbors outside the range stay global.
    @TestCase
    func case_cgnatNotGlobal(): Unit {
        @Expect(gu("::ffff:100.64.0.1"), false)
        @Expect(IPv4Address(100, 64, 0, 1).isGlobalUnicast(), false)
        @Expect(IPv4Address(100, 127, 255, 255).isGlobalUnicast(), false)
        @Expect(IPv4Address(100, 63, 255, 255).isGlobalUnicast(), true)
        @Expect(IPv4Address(100, 128, 0, 0).isGlobalUnicast(), true)
    }

    // More reserved prefixes (benchmarking, ORCHID, deprecated site-local,
    // new documentation range) per the IANA special-purpose registry.
    @TestCase
    func case_moreReservedPrefixesNotGlobal(): Unit {
        @Expect(gu("2001:2::1"), false)
        @Expect(gu("2001:10::1"), false)
        @Expect(gu("2001:20::1"), false)
        @Expect(gu("3fff::1"), false)
        @Expect(gu("fec0::1"), false)
    }

    // The <= operator orders scoped addresses by scope-id, keeping
    // a<=b && b<=a consistent with a==b (issue #2827).
    @TestCase
    func case_leConsistentWithEquality(): Unit {
        let a = (IPAddress.parse("fe80::1%1") as IPv6Address).getOrThrow()
        let b = (IPAddress.parse("fe80::1%2") as IPv6Address).getOrThrow()
        @Expect(a <= b, true)
        @Expect(b <= a, false)
        @Expect(a == b, false)
        let c = (IPAddress.parse("fe80::1%1") as IPv6Address).getOrThrow()
        @Expect(a <= c, true)
        @Expect(c <= a, true)
        @Expect(a == c, true)
        let d = (IPAddress.parse("::1") as IPv6Address).getOrThrow()
        let e = (IPAddress.parse("::1%1") as IPv6Address).getOrThrow()
        @Expect(d <= e, true)
        @Expect(e <= d, false)
        @Expect(d == e, false)
    }

    // Control group: previously excluded classes stay false, including
    // zone-qualified spellings (fixed upstream in 7f05bc34).
    @TestCase
    func case_excludedClassesStayFalse(): Unit {
        @Expect(gu("::1"), false)
        @Expect(gu("::"), false)
        @Expect(gu("fe80::1"), false)
        @Expect(gu("ff02::1"), false)
        @Expect(gu("fe80::1%2"), false)
        @Expect(gu("::1%1"), false)
        @Expect(gu("::1%0"), false)
        // A zone suffix must not flip the value classification of the
        // unspecified address either (issue cz-060 spellings).
        @Expect(gu("::%1"), false)
        @Expect(gu("::%5"), false)
    }

    // Sibling predicates are not affected by this change.
    @TestCase
    func case_siblingPredicatesUnchanged(): Unit {
        let mapped = (IPAddress.parse("::ffff:127.0.0.1") as IPv6Address).getOrThrow()
        @Expect(mapped.isIPv4Mapped(), true)
        @Expect(mapped.toIPv4Mapped().getOrThrow().isLoopback(), true)
        let ula = (IPAddress.parse("fc00::1") as IPv6Address).getOrThrow()
        @Expect(ula.isPrivate(), true)
        let zoneLoop = (IPAddress.parse("::1%1") as IPv6Address).getOrThrow()
        @Expect(zoneLoop.isLoopback(), true)
        @Expect(zoneLoop.isUnspecified(), false)
        let zoneUnspec = (IPAddress.parse("::%1") as IPv6Address).getOrThrow()
        @Expect(zoneUnspec.isUnspecified(), true)
    }
}
