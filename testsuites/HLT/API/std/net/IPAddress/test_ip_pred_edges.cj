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
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class Test_IPPredEdges {

    @TestCase
    func case_v4_pred_edges(): Unit {
        let lo = [126, 127]
        let l4 = (IPv4Address.parse("126.255.255.255") as IPv4Address).getOrThrow()
        @Expect(!l4.isLoopback())
        let l5 = (IPv4Address.parse("127.0.0.0") as IPv4Address).getOrThrow()
        @Expect(l5.isLoopback())
        let l6 = (IPv4Address.parse("127.255.255.255") as IPv4Address).getOrThrow()
        @Expect(l6.isLoopback())
        let l7 = (IPv4Address.parse("128.0.0.0") as IPv4Address).getOrThrow()
        @Expect(!l7.isLoopback())
        @Expect(!lo.contains(0))

        let u1 = (IPv4Address.parse("0.0.0.0") as IPv4Address).getOrThrow()
        @Expect(u1.isUnspecified())
        let u2 = (IPv4Address.parse("0.0.0.1") as IPv4Address).getOrThrow()
        @Expect(!u2.isUnspecified())

        let b1 = (IPv4Address.parse("255.255.255.254") as IPv4Address).getOrThrow()
        @Expect(!b1.isBroadcast())
        let b2 = (IPv4Address.parse("255.255.255.255") as IPv4Address).getOrThrow()
        @Expect(b2.isBroadcast())

        let m1 = (IPv4Address.parse("223.255.255.255") as IPv4Address).getOrThrow()
        @Expect(!m1.isMulticast())
        let m2 = (IPv4Address.parse("224.0.0.0") as IPv4Address).getOrThrow()
        @Expect(m2.isMulticast())
        let m3 = (IPv4Address.parse("239.255.255.255") as IPv4Address).getOrThrow()
        @Expect(m3.isMulticast())
        let m4 = (IPv4Address.parse("240.0.0.0") as IPv4Address).getOrThrow()
        @Expect(!m4.isMulticast())

        let k1 = (IPv4Address.parse("169.253.255.255") as IPv4Address).getOrThrow()
        @Expect(!k1.isLinkLocal())
        let k2 = (IPv4Address.parse("169.254.0.0") as IPv4Address).getOrThrow()
        @Expect(k2.isLinkLocal())
        let k3 = (IPv4Address.parse("169.254.255.255") as IPv4Address).getOrThrow()
        @Expect(k3.isLinkLocal())
        let k4 = (IPv4Address.parse("169.255.0.0") as IPv4Address).getOrThrow()
        @Expect(!k4.isLinkLocal())

        let p1 = (IPv4Address.parse("9.255.255.255") as IPv4Address).getOrThrow()
        @Expect(!p1.isPrivate())
        let p2 = (IPv4Address.parse("10.0.0.0") as IPv4Address).getOrThrow()
        @Expect(p2.isPrivate())
        let p3 = (IPv4Address.parse("10.255.255.255") as IPv4Address).getOrThrow()
        @Expect(p3.isPrivate())
        let p4 = (IPv4Address.parse("11.0.0.0") as IPv4Address).getOrThrow()
        @Expect(!p4.isPrivate())
        let p5 = (IPv4Address.parse("172.15.255.255") as IPv4Address).getOrThrow()
        @Expect(!p5.isPrivate())
        let p6 = (IPv4Address.parse("172.16.0.0") as IPv4Address).getOrThrow()
        @Expect(p6.isPrivate())
        let p7 = (IPv4Address.parse("172.31.255.255") as IPv4Address).getOrThrow()
        @Expect(p7.isPrivate())
        let p8 = (IPv4Address.parse("172.32.0.0") as IPv4Address).getOrThrow()
        @Expect(!p8.isPrivate())
        let p9 = (IPv4Address.parse("192.167.255.255") as IPv4Address).getOrThrow()
        @Expect(!p9.isPrivate())
        let p10 = (IPv4Address.parse("192.168.0.0") as IPv4Address).getOrThrow()
        @Expect(p10.isPrivate())
        let p11 = (IPv4Address.parse("192.168.255.255") as IPv4Address).getOrThrow()
        @Expect(p11.isPrivate())
        let p12 = (IPv4Address.parse("192.169.0.0") as IPv4Address).getOrThrow()
        @Expect(!p12.isPrivate())

        let g1 = (IPv4Address.parse("8.8.8.8") as IPv4Address).getOrThrow()
        @Expect(g1.isGlobalUnicast())
        let g2 = (IPv4Address.parse("224.0.0.1") as IPv4Address).getOrThrow()
        @Expect(!g2.isGlobalUnicast())
        let g3 = (IPv4Address.parse("0.0.0.0") as IPv4Address).getOrThrow()
        @Expect(!g3.isGlobalUnicast())
        let g4 = (IPv4Address.parse("127.0.0.1") as IPv4Address).getOrThrow()
        @Expect(!g4.isGlobalUnicast())
        let g5 = (IPv4Address.parse("169.254.1.1") as IPv4Address).getOrThrow()
        @Expect(!g5.isGlobalUnicast())
        let g6 = (IPv4Address.parse("255.255.255.255") as IPv4Address).getOrThrow()
        @Expect(!g6.isGlobalUnicast())
    }

    @TestCase
    func case_v6_pred_edges(): Unit {
        let a1 = (IPv6Address.parse("::1") as IPv6Address).getOrThrow()
        @Expect(a1.isLoopback())
        let a2 = (IPv6Address.parse("::2") as IPv6Address).getOrThrow()
        @Expect(!a2.isLoopback())
        let a3 = (IPv6Address.parse("::") as IPv6Address).getOrThrow()
        @Expect(!a3.isLoopback())
        @Expect(a3.isUnspecified())
        let a4 = (IPv6Address.parse("::1") as IPv6Address).getOrThrow()
        @Expect(!a4.isUnspecified())

        let c1 = (IPv6Address.parse("feff::") as IPv6Address).getOrThrow()
        @Expect(!c1.isMulticast())
        let c2 = (IPv6Address.parse("ff00::") as IPv6Address).getOrThrow()
        @Expect(c2.isMulticast())
        let c3 = (IPv6Address.parse("ff02::1") as IPv6Address).getOrThrow()
        @Expect(c3.isMulticast())
        let c4 = (IPv6Address.parse("ffff::") as IPv6Address).getOrThrow()
        @Expect(c4.isMulticast())
        let c5 = (IPv6Address.parse("8000::") as IPv6Address).getOrThrow()
        @Expect(!c5.isMulticast())

        let d1 = (IPv6Address.parse("fe70::") as IPv6Address).getOrThrow()
        @Expect(!d1.isLinkLocal())
        let d2 = (IPv6Address.parse("fe7f:ffff:ffff:ffff:ffff:ffff:ffff:ffff") as IPv6Address).getOrThrow()
        @Expect(!d2.isLinkLocal())
        let d3 = (IPv6Address.parse("fe80::") as IPv6Address).getOrThrow()
        @Expect(d3.isLinkLocal())
        let d4 = (IPv6Address.parse("febf:ffff:ffff:ffff:ffff:ffff:ffff:ffff") as IPv6Address).getOrThrow()
        @Expect(d4.isLinkLocal())
        let d5 = (IPv6Address.parse("fec0::") as IPv6Address).getOrThrow()
        @Expect(!d5.isLinkLocal())

        let e1 = (IPv6Address.parse("fbff::") as IPv6Address).getOrThrow()
        @Expect(!e1.isPrivate())
        let e2 = (IPv6Address.parse("fc00::") as IPv6Address).getOrThrow()
        @Expect(e2.isPrivate())
        let e3 = (IPv6Address.parse("fdff::") as IPv6Address).getOrThrow()
        @Expect(e3.isPrivate())
        let e4 = (IPv6Address.parse("fe00::") as IPv6Address).getOrThrow()
        @Expect(!e4.isPrivate())

        let f1 = (IPv6Address.parse("::fffe:0:0") as IPv6Address).getOrThrow()
        @Expect(!f1.isIPv4Mapped())
        let f2 = (IPv6Address.parse("::ffff:0:0") as IPv6Address).getOrThrow()
        @Expect(f2.isIPv4Mapped())
        let f3 = (IPv6Address.parse("::ffff:127.0.0.1") as IPv6Address).getOrThrow()
        @Expect(f3.isIPv4Mapped())
        let f4 = (IPv6Address.parse("2001:db8::") as IPv6Address).getOrThrow()
        @Expect(!f4.isIPv4Mapped())

        let t1 = (IPv6Address.parse("2000::") as IPv6Address).getOrThrow()
        @Expect(!t1.isTeredo())
        let t2 = (IPv6Address.parse("2001::") as IPv6Address).getOrThrow()
        @Expect(t2.isTeredo())
        let t3 = (IPv6Address.parse("2001:0:0:0:0:0:0:1") as IPv6Address).getOrThrow()
        @Expect(t3.isTeredo())
        let t4 = (IPv6Address.parse("2001:1::") as IPv6Address).getOrThrow()
        @Expect(!t4.isTeredo())
        let t5 = (IPv6Address.parse("2001:db8::") as IPv6Address).getOrThrow()
        @Expect(!t5.isTeredo())
        let t6 = (IPv6Address.parse("2002::") as IPv6Address).getOrThrow()
        @Expect(!t6.isTeredo())

        let h1 = (IPv6Address.parse("2606:4700::1") as IPv6Address).getOrThrow()
        @Expect(h1.isGlobalUnicast())
        let h2 = (IPv6Address.parse("fe80::1") as IPv6Address).getOrThrow()
        @Expect(!h2.isGlobalUnicast())
        let h3 = (IPv6Address.parse("ff02::1") as IPv6Address).getOrThrow()
        @Expect(!h3.isGlobalUnicast())
        let h4 = (IPv6Address.parse("::") as IPv6Address).getOrThrow()
        @Expect(!h4.isGlobalUnicast())
        let h5 = (IPv6Address.parse("::1") as IPv6Address).getOrThrow()
        @Expect(!h5.isGlobalUnicast())
    }

    @TestCase
    func case_v4_ctor_bigendian(): Unit {
        let viaCtor = IPv4Address(0x01020304u32)
        let viaParse = (IPv4Address.parse("1.2.3.4") as IPv4Address).getOrThrow()
        @Expect(viaCtor == viaParse)
        @Expect(viaCtor.toString() == "1.2.3.4")
        let viaCtor2 = IPv4Address(0x00000000u32)
        @Expect(viaCtor2.toString() == "0.0.0.0")
        @Expect(viaCtor2.isUnspecified())
    }

    @TestCase
    func case_construction_path_equality(): Unit {
        let b4 = Array<Byte>(4, repeat: 0)
        b4[0] = 192; b4[1] = 168; b4[2] = 1; b4[3] = 1
        let v4a = IPv4Address.readBigEndian(b4)
        let v4b = IPAddress.parse("192.168.1.1")
        @Expect(v4a == v4b)
        @Expect(v4a.hashCode() == v4b.hashCode())

        let b6 = Array<Byte>(16, repeat: 0)
        b6[15] = 1
        let v6a = IPv6Address.readBigEndian(b6)
        let v6b = IPAddress.parse("::1")
        @Expect(v6a == v6b)
        @Expect(v6a.hashCode() == v6b.hashCode())

        let v4 = IPv4Address(192, 168, 1, 1)
        let mapped = v4.toIPv6Mapped()
        let mappedParsed = IPAddress.parse("::ffff:192.168.1.1")
        @Expect(mapped == mappedParsed)
        @Expect(mapped.hashCode() == mappedParsed.hashCode())
        let compat = v4.toIPv6Compatible()
        let compatParsed = IPAddress.parse("::192.168.1.1")
        @Expect(compat == compatParsed)
        @Expect(compat.hashCode() == compatParsed.hashCode())

        let out4 = Array<Byte>(4, repeat: 0)
        let _ = v4b.writeBigEndian(out4)
        @Expect(IPv4Address.readBigEndian(out4) == v4b)
        let out6 = Array<Byte>(16, repeat: 0)
        let v6 = (IPAddress.parse("2001:db8::1") as IPv6Address).getOrThrow()
        let _ = v6.writeBigEndian(out6)
        @Expect(IPv6Address.readBigEndian(out6) == v6)

        let sa1 = IPSocketAddress(mapped, 80)
        let sa2 = IPSocketAddress(mappedParsed, 80)
        @Expect(sa1 == sa2)
        @Expect(sa1.hashCode() == sa2.hashCode())
    }
}
