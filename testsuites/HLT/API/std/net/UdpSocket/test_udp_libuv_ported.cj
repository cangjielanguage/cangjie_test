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

@Test
public class Test_UdpLibuvPorted {

    @TestCase
    func case_send_unreachable_loop_no_hang(): Unit {
        let u = UdpSocket(bindAt: 0u16)
        u.bind()
        let dst = IPSocketAddress(IPv4Address.parse("192.0.2.3"), 9)
        var sends = 0
        let t0 = DateTime.now()
        for (i in 1..1001) {
            try {
                u.sendTo(dst, Array<Byte>(1024, repeat: 0u8))
                sends += 1
            } catch (e: Exception) {
                sends += 1  // ENETUNREACH-class errors are libuv-tolerated
            }
        }
        let ms = (DateTime.now() - t0).toMilliseconds()
        @Expect(sends == 1000)
        @Expect(ms < 5000)
        let peer = UdpSocket(bindAt: 0u16)
        peer.bind()
        peer.receiveTimeout = Some(Duration.second * 2)
        u.sendTo(IPSocketAddress(IPv4Address.parse("127.0.0.1"), saPort(peer.localAddress)), [5u8, 5u8])
        let (_, n) = peer.receiveFrom(Array<Byte>(8, repeat: 0u8))
        @Expect(n == 2)
        u.close()
        peer.close()
    }
}
