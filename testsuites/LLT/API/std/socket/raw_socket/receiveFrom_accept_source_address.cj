/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC-PIPE-0: %run %run_opt %output %run_utest_opt

/*
 * Test description: RawSocket.receiveFrom and RawSocket.accept must report the
 * real source/peer address instead of all-zero bytes. The underlying
 * copy-in-only FFI path used to drop the address written by the kernel into a
 * private buffer, so callers always observed a zero-filled RawAddress.
 * Test API: public func receiveFrom(buffer: Array<Byte>, flags: Int32): (RawAddress, Int64) (RawSocket)
 *           public func accept(timeout!: ?Duration): RawSocket (RawSocket)
 */

import std.net.*
import std.time.*
import std.sync.*

func isAllZero(b: Array<Byte>): Bool {
    for (x in b) {
        if (x != 0) {
            return false
        }
    }
    return true
}

func v4Addr(ip: Array<Byte>, port: UInt16): RawAddress {
    let b = Array<Byte>(16, repeat: 0)
    b[0] = 0x02
    b[1] = 0x00
    b[2] = UInt8((port >> 8) & 0xFFu16)
    b[3] = UInt8(port & 0xFFu16)
    for (i in 0..4) {
        b[4 + i] = ip[i]
    }
    return RawAddress(b)
}

func rawPort(ra: RawAddress): UInt16 {
    let b = ra.addr
    return UInt16(b[2]) * 256u16 + UInt16(b[3])
}

func isLoopbackV4(ra: RawAddress): Bool {
    let b = ra.addr
    return b[4] == 127u8 && b[5] == 0u8 && b[6] == 0u8 && b[7] == 1u8
}

@Test
class TestReceiveFromSourceAddress {
    @TestCase
    func udp_receiveFrom_returns_sender_address(): Unit {
        let server = RawSocket(SocketDomain.IPV4, SocketType.DATAGRAM, ProtocolType.UDP)
        server.bind(v4Addr([127, 0, 0, 1], 0u16))
        let serverPort = rawPort(server.localAddress)
        let client = RawSocket(SocketDomain.IPV4, SocketType.DATAGRAM, ProtocolType.UDP)
        client.bind(v4Addr([127, 0, 0, 1], 0u16))
        let clientPort = rawPort(client.localAddress)
        client.sendTo(v4Addr([127, 0, 0, 1], serverPort), Array<Byte>(64, repeat: 7u8), 0)
        server.readTimeout = Duration.second * 5
        let (from, n) = server.receiveFrom(Array<Byte>(100, repeat: 0), 0)
        @Expect(n, 64)
        @Expect(isAllZero(from.addr), false)
        @Expect(isLoopbackV4(from), true)
        @Expect(rawPort(from), clientPort)
        client.close()
        server.close()
    }
}

@Test
class TestAcceptPeerAddress {
    @TestCase
    func tcp_accept_returns_peer_address(): Unit {
        let server = RawSocket(SocketDomain.IPV4, SocketType.STREAM, ProtocolType.TCP)
        server.bind(v4Addr([127, 0, 0, 1], 0u16))
        let serverPort = rawPort(server.localAddress)
        server.listen(5)
        let clientPortBox = AtomicInt64(0)
        let f = spawn {
            let cli = RawSocket(SocketDomain.IPV4, SocketType.STREAM, ProtocolType.TCP)
            try {
                cli.bind(v4Addr([127, 0, 0, 1], 0u16))
                clientPortBox.store(Int64(rawPort(cli.localAddress)))
                cli.connect(v4Addr([127, 0, 0, 1], serverPort), timeout: Some(Duration.second * 5))
                cli.send([1, 2, 3], 0)
                sleep(Duration.millisecond * 300)
                cli.close()
            } catch (e: Exception) {
                clientPortBox.store(-1)
                println("client error: ${e.message}")
            }
        }
        let conn = server.accept(timeout: Some(Duration.second * 5))
        let ra = conn.remoteAddress
        @Expect(isAllZero(ra.addr), false)
        @Expect(isLoopbackV4(ra), true)
        @Expect(Int64(rawPort(ra)), clientPortBox.load())
        conn.close()
        try {
            f.get()
        } catch (e: Exception) {
            println("future error: ${e.message}")
        }
        server.close()
    }
}
