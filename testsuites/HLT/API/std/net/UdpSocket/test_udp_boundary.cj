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

func saPort(sa: SocketAddress): UInt16 {
    return (sa as IPSocketAddress).getOrThrow().port
}

@When[os == "Windows"]
@Test
public class Test_UdpBoundary {

    @TestCase
    func case_send_size_boundary(): Unit {
        try (server = UdpSocket(bindAt: 0u16)) {
            server.bind()
            let sport = saPort(server.localAddress)
            try (client = UdpSocket(bindAt: 0u16)) {
                client.bind()
                let max = Array<Byte>(65507, repeat: 1u8)
                client.sendTo(IPSocketAddress("127.0.0.1", sport), max)
                server.receiveTimeout = Some(Duration.second * 2)
                let buf = Array<Byte>(65510, repeat: 0u8)
                let (_, n) = server.receiveFrom(buf)
                @Expect(n == 65507)
                for (size in [65508, 65535, 65536, 70000, 1048576]) {
                    var threw = false
                    var msg = ""
                    try {
                        client.sendTo(IPSocketAddress("127.0.0.1", sport),
                            Array<Byte>(size, repeat: 1u8))
                    } catch (e: SocketException) {
                        threw = true
                        msg = "${e}"
                    }
                    @Expect(threw)
                    @Expect(msg.contains("65507"))
                }
            }
        }
    }

    @TestCase
    func case_connected_send_boundary(): Unit {
        try (server = UdpSocket(bindAt: 0u16)) {
            server.bind()
            let sport = saPort(server.localAddress)
            try (client = UdpSocket(bindAt: 0u16)) {
                client.bind()
                client.connect(IPSocketAddress("127.0.0.1", sport))
                var threw = false
                try {
                    client.send(Array<Byte>(65536, repeat: 2u8))
                } catch (e: SocketException) {
                    threw = true
                }
                @Expect(threw)
                client.disconnect()
            }
        }
    }

    @TestCase
    func case_broadcast_effect(): Unit {
        try (s = UdpSocket(bindAt: 0u16)) {
            s.bind()
            let bcast = IPSocketAddress.parse("255.255.255.255:9")
            var before = false
            try {
                s.sendTo(bcast, [1u8, 2u8])
            } catch (e: SocketException) {
                before = true
            }
            @Expect(before)
            s.setSocketOptionBool(OptionLevel.SOCKET, OptionName.SO_BROADCAST, true)
            @Expect(s.getSocketOptionBool(OptionLevel.SOCKET, OptionName.SO_BROADCAST))
            s.sendTo(bcast, [1u8, 2u8])
            s.setSocketOptionBool(OptionLevel.SOCKET, OptionName.SO_BROADCAST, false)
        }
    }
}
