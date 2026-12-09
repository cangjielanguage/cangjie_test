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
public class Test_UDPReceiveFromEdges {

    @TestCase
    func case_normal_receivefrom_control(): Unit {
        try (server = UdpSocket(bindAt: 0u16)) {
            server.bind()
            let sport = (server.localAddress as IPSocketAddress).getOrThrow().port
            try (client = UdpSocket(bindAt: 0u16)) {
                client.bind()
                let cport = (client.localAddress as IPSocketAddress).getOrThrow().port
                client.sendTo(IPSocketAddress("127.0.0.1", sport), Array<Byte>(32, repeat: 3u8))
                server.receiveTimeout = Some(Duration.second * 2)
                let (from, n) = server.receiveFrom(Array<Byte>(64, repeat: 0))
                @Expect(n == 32)
                let fport = (from as IPSocketAddress).getOrThrow().port
                @Expect(fport == cport)
            }
        }
    }

    @TestCase
    func case_empty_buffer_throws_socket_exception(): Unit {
        try (s = UdpSocket(bindAt: 0u16)) {
            s.bind()
            var socketEx = false
            try {
                let _ = s.receiveFrom(Array<Byte>(0, repeat: 0))
            } catch (e: SocketException) {
                socketEx = true
            } catch (e: Exception) {
                socketEx = false
            }
            @Expect(socketEx)
        }
    }

    @TestCase
    func case_truncation_reports_real_size(): Unit {
        try (server = UdpSocket(bindAt: 0u16)) {
            server.bind()
            let sport = (server.localAddress as IPSocketAddress).getOrThrow().port
            try (client = UdpSocket(bindAt: 0u16)) {
                client.bind()
                client.sendTo(IPSocketAddress("127.0.0.1", sport),
                    Array<Byte>(100, { i => UInt8(i % 256) }))
                server.receiveTimeout = Some(Duration.second * 2)
                let buf = Array<Byte>(10, repeat: 0)
                var threw = false
                var n: Int64 = -1
                try {
                    let (_, got) = server.receiveFrom(buf)
                    n = got
                } catch (e: Exception) {
                    threw = true
                }
                @Expect(!threw)
                @Expect(n == 100)
            }
        }
    }
}
