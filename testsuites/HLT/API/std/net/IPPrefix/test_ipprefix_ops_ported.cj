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

func onesCount(bytes: Array<UInt8>): Int64 {
    var c: Int64 = 0
    for (b in bytes) {
        var v: UInt8 = b
        while (v != 0) {
            if ((v & 1) == 1) { c += 1 }
            v = v >> 1
        }
    }
    return c
}

@Test
public class Test_IPPrefixOpsPorted {

    @TestCase
    func case_netmask_xor_bitcount_sweep(): Unit {
        for (len in 0..33) {
            let pf = IPPrefix.parse("1.2.3.4/${len}")
            let nb = pf.netmask().getAddressBytes()
            let hb = pf.hostmask().getAddressBytes()
            @Expect(nb.size == 4)
            @Expect(hb.size == 4)
            var xorOk = true
            for (i in 0..4) {
                if ((nb[i] ^ hb[i]) != 255) { xorOk = false }
            }
            @Expect(xorOk)
            @Expect(onesCount(nb) == len)
        }
        for (len in 0..129) {
            let pf = IPPrefix.parse("2001:db8::1/${len}")
            let nb = pf.netmask().getAddressBytes()
            let hb = pf.hostmask().getAddressBytes()
            @Expect(nb.size == 16)
            @Expect(hb.size == 16)
            var xorOk = true
            for (i in 0..16) {
                if ((nb[i] ^ hb[i]) != 255) { xorOk = false }
            }
            @Expect(xorOk)
            @Expect(onesCount(nb) == len)
        }
    }

    @TestCase
    func case_masked_property_sweep(): Unit {
        let rng = Random(20260228)
        for (i in 0..200) {
            let len = (rng.nextInt64() & 0x7FFF) % 33
            let a = UInt8(rng.nextInt64() & 0xFF)
            let b = UInt8(rng.nextInt64() & 0xFF)
            let c = UInt8(rng.nextInt64() & 0xFF)
            let d = UInt8(rng.nextInt64() & 0xFF)
            let s = "${a}.${b}.${c}.${d}/${len}"
            let p = IPPrefix.tryParse(s).getOrThrow()
            let m = p.masked()
            @Expect(m == m.masked())
            @Expect(m.toString() == "${m.network()}/${len}")
            @Expect(m.contains(m.network()))
            @Expect(m.contains(m.broadcast()))
        }
        for (i in 0..200) {
            let len = (rng.nextInt64() & 0x7FFF) % 129
            var groups = Array<String>(8, repeat: "")
            for (k in 0..8) {
                groups[k] = UInt16(rng.nextInt64() & 0xFFFF).format("x")
            }
            var addrStr = ""
            for (k in 0..8) {
                addrStr = if (k == 0) { groups[k] } else { addrStr + ":" + groups[k] }
            }
            let s = "${addrStr}/${len}"
            let p = IPPrefix.tryParse(s).getOrThrow()
            let m = p.masked()
            @Expect(m == m.masked())
            @Expect(m.contains(m.network()))
            @Expect(m.contains(m.broadcast()))
        }
    }

    @TestCase
    func case_host_bits_ops_mask_first(): Unit {
        let host = IPPrefix.parse("192.168.1.1/24")
        let net = IPPrefix.parse("192.168.1.0/24")
        @Expect(host.network().toString() == "192.168.1.0")
        @Expect(host.broadcast().toString() == "192.168.1.255")
        @Expect(host.netmask().toString() == "255.255.255.0")
        @Expect(host.contains(net))
        @Expect(net.contains(host))
        let inner26 = IPPrefix.parse("192.168.1.64/26")
        @Expect(net.contains(inner26))
        let outside = IPPrefix.parse("10.0.0.0/8")
        @Expect(!net.contains(outside))
        @Expect(!host.contains(outside))
        let big = IPPrefix.parse("10.0.0.0/8")
        let qHost = IPPrefix.parse("10.1.2.3/8")
        @Expect(big.contains(qHost))
        @Expect(big.overlaps(qHost))
        @Expect(!(host == net))
        @Expect(host.hashCode() != net.hashCode())
        let same = IPPrefix.parse("192.168.1.1/24")
        @Expect(host == same)
        @Expect(host.hashCode() == same.hashCode())
    }

    @TestCase
    func case_getprefix_validation(): Unit {
        let a = IPAddress.parse("1.2.3.4")
        let p24 = a.getPrefix(24)
        @Expect(p24.toString() == "1.2.3.4/24")
        @Expect(p24 == IPPrefix.parse("1.2.3.4/24"))
        @Expect(p24.masked().toString() == "1.2.3.0/24")
        var threw = false
        try {
            a.getPrefix(33)
        } catch (e: IllegalArgumentException) {
            threw = true
        }
        @Expect(threw)
        let v6 = IPAddress.parse("2001:db8::1")
        let p64 = v6.getPrefix(64)
        @Expect(p64.toString() == "2001:db8::1/64")
        var threw6 = false
        try {
            v6.getPrefix(129)
        } catch (e: IllegalArgumentException) {
            threw6 = true
        }
        @Expect(threw6)
    }

    @TestCase
    func case_zone_derived_drop(): Unit {
        let z = IPPrefix.parse("fe80::1%1/64")
        @Expect(z.toString() == "fe80::1%1/64")
        @Expect(z.network().toString() == "fe80::")
        @Expect(z.broadcast().toString() == "fe80::ffff:ffff:ffff:ffff")
        @Expect(z.masked().toString() == "fe80::/64")
        @Expect(z.netmask().toString() == "ffff:ffff:ffff:ffff::")
    }
}
