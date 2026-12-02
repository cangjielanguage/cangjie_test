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

// Low-level structs and enums: SocketDomain, SocketType, ProtocolType,
// OptionLevel, OptionName, SocketOptions, SocketNet, SocketKeepAliveConfig, RawAddress.
@Test
public class Test_SocketStructs {

    // Case 1: SocketDomain constants, equality, toString, hashCode.
    // Note: NETLINK/PACKET are Linux-only constants, not exposed on Windows.
    @TestCase
    func case_socket_domain(): Unit {
        @Expect(SocketDomain.IPV4 == SocketDomain(2))
        @Expect(SocketDomain.IPV4 != SocketDomain.IPV6)
        @Expect(SocketDomain.IPV4 != SocketDomain.UNIX)
        @Expect(SocketDomain.IPV4.hashCode() == SocketDomain(2).hashCode())
        @Expect(SocketDomain.IPV4.toString().size > 0)
        @Expect(SocketDomain(2).toString().size > 0)
    }

    // Case 2: SocketType constants per documented values.
    @TestCase
    func case_socket_type(): Unit {
        @Expect(SocketType.STREAM == SocketType(1))
        @Expect(SocketType.DATAGRAM == SocketType(2))
        @Expect(SocketType.RAW == SocketType(3))
        @Expect(SocketType.SEQPACKET == SocketType(5))
        @Expect(SocketType.STREAM != SocketType.DATAGRAM)
        @Expect(SocketType.STREAM.hashCode() == SocketType(1).hashCode())
        @Expect(SocketType.STREAM.toString().size > 0)
    }

    // Case 3: ProtocolType constants are stable IP protocol numbers.
    @TestCase
    func case_protocol_type(): Unit {
        @Expect(ProtocolType.Unspecified == ProtocolType(0))
        @Expect(ProtocolType.ICMP == ProtocolType(1))
        @Expect(ProtocolType.IPV4 == ProtocolType(4))
        @Expect(ProtocolType.TCP == ProtocolType(6))
        @Expect(ProtocolType.UDP == ProtocolType(17))
        @Expect(ProtocolType.IPV6 == ProtocolType(41))
        @Expect(ProtocolType.RAW == ProtocolType(255))
        @Expect(ProtocolType.TCP != ProtocolType.UDP)
        @Expect(ProtocolType.TCP.hashCode() == ProtocolType(6).hashCode())
        @Expect(ProtocolType.TCP.toString().size > 0)
    }

    // Case 4: OptionLevel / OptionName / SocketOptions constants usable;
    // documented fixed values asserted, others referenced only.
    @TestCase
    func case_option_constants(): Unit {
        @Expect(OptionLevel.IP == 0)
        @Expect(OptionLevel.ICMP == 1)
        @Expect(OptionLevel.TCP == 6)
        @Expect(OptionLevel.UDP == 17)
        @Expect(OptionLevel.RAW == 255)

        @Expect(OptionName.SO_DEBUG == 0x0001)
        @Expect(OptionName.TCP_NODELAY == 0x0001)
        let names = [
            OptionName.IP_HDRINCL, OptionName.IP_TOS, OptionName.IP_TTL,
            OptionName.SO_ACCEPTCONN, OptionName.SO_BROADCAST, OptionName.SO_DEBUG,
            OptionName.SO_DONTROUTE, OptionName.SO_ERROR, OptionName.SO_KEEPALIVE,
            OptionName.SO_LINGER, OptionName.SO_OOBINLINE, OptionName.SO_RCVBUF,
            OptionName.SO_RCVTIMEO, OptionName.SO_REUSEADDR, OptionName.SO_SNDBUF,
            OptionName.SO_SNDTIMEO, OptionName.TCP_KEEPCNT, OptionName.TCP_KEEPIDLE,
            OptionName.TCP_KEEPINTVL, OptionName.TCP_NODELAY
        ]
        @Expect(names.size == 20)

        @Expect(SocketOptions.IPPROTO_TCP == 6)
        @Expect(SocketOptions.IPPROTO_UDP == 17)
        @Expect(SocketOptions.TCP_NODELAY == 0x0001)
        @Expect(SocketOptions.SO_KEEPALIVE != OptionName.SO_DEBUG)
        @Expect(SocketOptions.SO_LINGER != SocketOptions.SO_SNDBUF)
    }

    // Case 5: SocketNet enum values, equality and toString.
    @TestCase
    func case_socket_net(): Unit {
        @Expect(SocketNet.TCP == SocketNet.TCP)
        @Expect(SocketNet.TCP != SocketNet.UDP)
        @Expect(SocketNet.UDP != SocketNet.UNIX)
        @Expect(SocketNet.TCP.toString().size > 0)
        @Expect(SocketNet.UDP.toString().size > 0)
        @Expect(SocketNet.UNIX.toString().size > 0)
    }

    // Case 6: SocketKeepAliveConfig defaults, custom init, equality, toString.
    @TestCase
    func case_keepalive_config(): Unit {
        let def = SocketKeepAliveConfig()
        @Expect(def.idle == Duration.second * 45)
        @Expect(def.interval == Duration.second * 5)
        @Expect(def.count == 5)
        let a = SocketKeepAliveConfig(idle: Duration.second * 9, interval: Duration.second * 4, count: 7)
        @Expect(a.idle == Duration.second * 9)
        @Expect(a.interval == Duration.second * 4)
        @Expect(a.count == 7)
        @Expect(a == SocketKeepAliveConfig(idle: Duration.second * 9, interval: Duration.second * 4, count: 7))
        @Expect(a != def)
        @Expect(a.toString().size > 0)
    }

    // Case 7: RawAddress byte roundtrip.
    @TestCase
    func case_raw_address(): Unit {
        let bytes: Array<Byte> = [192, 168, 1, 1]
        let addr = RawAddress(bytes)
        let back = addr.addr
        @Expect(back.size == 4)
        @Expect(back[0] == 192 && back[1] == 168 && back[2] == 1 && back[3] == 1)
    }

    // Case 8: AddressFamily constants and struct behavior.
    @TestCase
    func case_address_family(): Unit {
        @Expect(AddressFamily.INET != AddressFamily.INET6)
        @Expect(AddressFamily.INET != AddressFamily.UNIX)
        @Expect(AddressFamily.UNSPEC != AddressFamily.INET)
        let custom = AddressFamily("CUSTOM", 9999)
        @Expect(custom.name == "CUSTOM")
        @Expect(custom.value == 9999)
        @Expect(custom.toString().size > 0)
        @Expect(custom == AddressFamily("CUSTOM", 9999))
        @Expect(custom != AddressFamily.INET)
    }
}
