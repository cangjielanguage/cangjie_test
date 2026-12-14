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
 * Test description: Test that receiving a zero-length UDP datagram returns
 *                   (addr, 0) with the socket staying usable, and that
 *                   repeated short-lived sockets on this path stay stable.
 *                   A zero-length datagram cannot be sent through the public
 *                   UdpSocket API, so a raw libc sendto is used as the peer.
 * Test API: public override func receiveFrom(buffer: Array<Byte>): (SocketAddress, Int64)
 */

import std.unittest.*
import std.unittest.testmacro.*
import std.net.*

@When[os != "Windows"]
foreign func socket(domain: Int32, `type`: Int32, protocol: Int32): Int32

@When[os != "Windows"]
foreign func sendto(fd: Int32, buf: CPointer<Byte>, len: UIntNative, flags: Int32, addr: CPointer<Byte>, addrlen: UInt32): IntNative

@When[os != "Windows"]
foreign func close(fd: Int32): Int32

@When[os != "Windows"]
func sendEmptyDatagram(port: UInt16): Bool {
    unsafe {
        let fd = socket(2, 2, 0) // AF_INET, SOCK_DGRAM
        if (fd < 0) {
            return false
        }
        let addr = Array<Byte>(16, repeat: 0)
        addr[0] = 2 // sin_family = AF_INET
        addr[2] = Byte((port >> 8) & 0xff) // sin_port, network byte order
        addr[3] = Byte(port & 0xff)
        addr[4] = 127 // sin_addr = 127.0.0.1
        addr[7] = 1
        let handle = acquireArrayRawData(addr)
        // len = 0: the buffer is never read; pass a valid pointer anyway
        let sent = sendto(fd, handle.pointer, 0, 0, handle.pointer, 16)
        releaseArrayRawData(handle)
        close(fd)
        return sent == 0
    }
}

@When[os != "Windows"]
@Test
public class Test_Udp_Empty_Datagram_Refcount {
    @TestCase
    func emptyDatagramReceiveReturnsZeroAndSocketStaysUsable(): Unit {
        let receiver = UdpSocket(bindAt: IPSocketAddress(IPv4Address.localhost, 0))
        receiver.bind()
        receiver.receiveTimeout = Some(Duration.second * 10)
        let addr = (receiver.localAddress as IPSocketAddress).getOrThrow()

        @Expect(sendEmptyDatagram(addr.port), true)

        let buf = Array<Byte>(64, repeat: 0)
        let (from, n) = receiver.receiveFrom(buf)
        @Expect(n, 0)
        match (from as IPSocketAddress) {
            case Some(sa) => @Expect(sa.address == IPv4Address.localhost, true)
            case None => @Expect(false, true)
        }

        // the socket must remain usable after the zero-length datagram
        let sender = UdpSocket(bindAt: IPSocketAddress(IPv4Address.localhost, 0))
        sender.bind()
        sender.sendTo(receiver.localAddress, Array<Byte>(1, repeat: 66))
        let (_, n1) = receiver.receiveFrom(buf)
        @Expect(n1, 1)
        @Expect(buf[0], 66)

        receiver.close()
        sender.close()
    }

    @TestCase
    func emptyDatagramRoundsRemainStable(): Unit {
        let rounds: Int64 = 100
        for (_ in 0..rounds) {
            let receiver = UdpSocket(bindAt: IPSocketAddress(IPv4Address.localhost, 0))
            receiver.bind()
            receiver.receiveTimeout = Some(Duration.second * 10)
            let addr = (receiver.localAddress as IPSocketAddress).getOrThrow()

            @Expect(sendEmptyDatagram(addr.port), true)

            let buf = Array<Byte>(64, repeat: 0)
            let (_, n) = receiver.receiveFrom(buf)
            @Expect(n, 0)

            receiver.close()
        }
    }
}
