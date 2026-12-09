/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args

/*
 * Test description: Test that a zero-length sendTo is rejected with an explicit
 *                   "empty payload" SocketException instead of being misreported
 *                   as "Socket is already closed", and that a closed socket still
 *                   reports the closed state.
 * Test API: public func sendTo(recipient: SocketAddress, payload: Array<Byte>): Unit
 *           public override func receiveFrom(buffer: Array<Byte>): (SocketAddress, Int64)
 */

import std.unittest.*
import std.unittest.testmacro.*
import std.net.*

@Test
class Test_Udp_Zero_Payload_Send {
    @TestCase
    func test_zero_length_sendto_reports_empty_payload(): Unit {
        let server = UdpSocket(bindAt: IPSocketAddress(IPv4Address.localhost, 0))
        server.bind()
        let client = UdpSocket(bindAt: IPSocketAddress(IPv4Address.localhost, 0))
        client.bind()

        var sum = 0
        try {
            client.sendTo(server.localAddress, Array<Byte>(0, repeat: 0))
            @Expect(false)
        } catch (e: SocketException) {
            sum += 1
            @Expect(e.message.contains("empty payload"), true)
        }
        @Expect(sum, 1)

        // the socket must remain usable after the rejection
        client.sendTo(server.localAddress, Array<Byte>(1, repeat: 65))
        let buf = Array<Byte>(100, repeat: 0)
        let (_, n) = server.receiveFrom(buf)
        @Expect(n, 1)
        @Expect(buf[0], 65)

        client.close()
        server.close()
    }

    @TestCase
    func test_closed_socket_sendto_still_reports_closed(): Unit {
        let server = UdpSocket(bindAt: IPSocketAddress(IPv4Address.localhost, 0))
        server.bind()
        let client = UdpSocket(bindAt: IPSocketAddress(IPv4Address.localhost, 0))
        client.bind()
        client.close()

        try {
            client.sendTo(server.localAddress, Array<Byte>(1, repeat: 65))
            @Expect(false)
        } catch (e: SocketException) {
            // the public layer rejects a closed socket with its own closed-state
            // message before the impl layer is reached
            @Expect(e.message.contains("closed"), true)
        }
        server.close()
    }
}
