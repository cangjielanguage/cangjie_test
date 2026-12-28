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

func saPort(sa: SocketAddress): UInt16 {
    return (sa as IPSocketAddress).getOrThrow().port
}

@Test
public class Test_UdpCommunication {

    @TestCase
    func case_sendto_receivefrom(): Unit {
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let serverData = AtomicInt64(-1)
        let serverSenderOk = AtomicBool(false)
        let serverTask = spawn {
            let server = UdpSocket(bindAt: 0)
            try {
                server.bind()
                portRef.store(Int64(saPort(server.localAddress)))
                ready.dec()
                let buf = Array<Byte>(32, repeat: 0)
                let (sender, n) = server.receiveFrom(buf)
                serverData.store(n)
                let ipSender = sender as IPSocketAddress
                serverSenderOk.store(
                    ipSender.isSome() && ipSender.getOrThrow().address == IPAddress.parse("127.0.0.1")
                )
                server.sendTo(sender, buf[0..n])
            } finally {
                server.close()
                done.dec()
            }
        }
        ready.waitUntilZero()
        let port = UInt16(portRef.load())

        let client = UdpSocket(bindAt: 0)
        client.sendTimeout = Some(Duration.second * 2)
        client.receiveTimeout = Some(Duration.second * 3)
        client.bind()
        @Expect(saPort(client.localAddress) > 0)
        client.sendTo(IPSocketAddress("127.0.0.1", port), "ping udp".toArray())
        let rbuf = Array<Byte>(32, repeat: 0)
        let (from, rn) = client.receiveFrom(rbuf)
        @Expect(String.fromUtf8(rbuf[0..rn]) == "ping udp")
        @Expect(saPort(from) == port)
        client.close()
        done.waitUntilZero()
        serverTask.get()
        @Expect(serverData.load() == 8)
        @Expect(serverSenderOk.load())
    }

    @TestCase
    func case_connect_disconnect(): Unit {
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let serverData = AtomicInt64(-1)
        let serverTask = spawn {
            let server = UdpSocket(bindAt: 0)
            try {
                server.bind()
                portRef.store(Int64(saPort(server.localAddress)))
                ready.dec()
                let buf = Array<Byte>(32, repeat: 0)
                let (sender, n) = server.receiveFrom(buf)
                serverData.store(n)
                server.sendTo(sender, buf[0..n])
            } finally {
                server.close()
                done.dec()
            }
        }
        ready.waitUntilZero()
        let port = UInt16(portRef.load())

        let client = UdpSocket(bindAt: 0)
        client.receiveTimeout = Some(Duration.second * 3)
        client.bind()
        client.connect(IPSocketAddress("127.0.0.1", port))
        @Expect(client.remoteAddress.isSome())
        client.send("connected udp".toArray())
        let rbuf = Array<Byte>(32, repeat: 0)
        let rn = client.receive(rbuf)
        @Expect(String.fromUtf8(rbuf[0..rn]) == "connected udp")
        client.disconnect()
        @Expect(client.remoteAddress.isNone())
        client.close()
        done.waitUntilZero()
        serverTask.get()
        @Expect(serverData.load() == 13)
    }

    @TestCase
    func case_receive_timeout(): Unit {
        let server = UdpSocket(bindAt: 0)
        server.receiveTimeout = Some(Duration.millisecond * 300)
        server.bind()
        let buf = Array<Byte>(16, repeat: 0)
        var caught = false
        try {
            let (_, _) = server.receiveFrom(buf)
        } catch (e: SocketTimeoutException) {
            caught = true
        }
        @Expect(caught)
        server.close()
    }

    @TestCase
    func case_options(): Unit {
        let sock = UdpSocket(bindAt: 0)
        sock.setSocketOptionBool(OptionLevel.SOCKET, OptionName.SO_BROADCAST, true)
        @Expect(sock.getSocketOptionBool(OptionLevel.SOCKET, OptionName.SO_BROADCAST))
        sock.setSocketOptionBool(OptionLevel.SOCKET, OptionName.SO_BROADCAST, false)
        @Expect(!sock.getSocketOptionBool(OptionLevel.SOCKET, OptionName.SO_BROADCAST))

        @Expect(sock.receiveBufferSize > 0)
        @Expect(sock.sendBufferSize > 0)
        sock.receiveBufferSize = 32768
        sock.sendBufferSize = 16384
        @Expect(sock.receiveBufferSize > 0)
        @Expect(sock.sendBufferSize > 0)

        sock.sendTimeout = Some(Duration.second * 5)
        @Expect(sock.sendTimeout == Some(Duration.second * 5))
        sock.receiveTimeout = Some(Duration.second * 6)
        @Expect(sock.receiveTimeout == Some(Duration.second * 6))

        @Expect(sock.toString().size > 0)
        sock.close()
        @Expect(sock.isClosed())
    }

    @TestCase
    func case_datagram_edges(): Unit {
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let firstDone = SyncCounter(1)
        let done = SyncCounter(1)
        let firstLen = AtomicInt64(-2)
        let firstTimedOut = AtomicBool(false)
        let secondOk = AtomicBool(false)
        let serverTask = spawn {
            let server = UdpSocket(bindAt: 0)
            try {
                server.bind()
                portRef.store(Int64(saPort(server.localAddress)))
                ready.dec()
                server.receiveTimeout = Some(Duration.second * 2)
                let buf1 = Array<Byte>(16, repeat: 0)
                try {
                    let (_, n1) = server.receiveFrom(buf1)
                    firstLen.store(n1)
                } catch (e: SocketTimeoutException) {
                    firstTimedOut.store(true)
                } finally {
                    firstDone.dec()
                }
                let buf2 = Array<Byte>(16, repeat: 0)
                let (_, n2) = server.receiveFrom(buf2)
                secondOk.store(n2 == 5 && buf2[0] == 1 && buf2[4] == 5)
            } finally {
                server.close()
                done.dec()
            }
        }
        ready.waitUntilZero()
        let port = UInt16(portRef.load())

        let client = UdpSocket(bindAt: 0)
        client.bind()
        var zeroSendRejected = false
        try {
            client.sendTo(IPSocketAddress("127.0.0.1", port), [])
        } catch (e: SocketException) {
            zeroSendRejected = true
        }
        client.sendTo(IPSocketAddress("127.0.0.1", port), [1, 2, 3, 4, 5])
        firstDone.waitUntilZero()
        client.sendTo(IPSocketAddress("127.0.0.1", port), [1, 2, 3, 4, 5])
        done.waitUntilZero()
        serverTask.get()
        @Expect(zeroSendRejected)
        @Expect(firstLen.load() == 5)
        @Expect(secondOk.load())
        client.close()
    }

    @TestCase
    func case_large_datagram(): Unit {
        const SIZE: Int64 = 8192
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let serverLen = AtomicInt64(-1)
        let serverMatch = AtomicBool(false)
        let serverTask = spawn {
            let server = UdpSocket(bindAt: 0)
            try {
                server.bind()
                portRef.store(Int64(saPort(server.localAddress)))
                ready.dec()
                let buf = Array<Byte>(SIZE, repeat: 0)
                let (_, n) = server.receiveFrom(buf)
                serverLen.store(n)
                var patternOk = true
                for (i in 0..n) {
                    if (buf[i] != Byte(i % 7)) { patternOk = false; break }
                }
                serverMatch.store(patternOk)
            } finally {
                server.close()
                done.dec()
            }
        }
        ready.waitUntilZero()
        let port = UInt16(portRef.load())

        let client = UdpSocket(bindAt: 0)
        client.bind()
        var payload = Array<Byte>(SIZE, repeat: 0)
        for (i in 0..SIZE) { payload[i] = Byte(i % 7) }
        client.sendTo(IPSocketAddress("127.0.0.1", port), payload)
        done.waitUntilZero()
        serverTask.get()
        @Expect(serverLen.load() == SIZE)
        @Expect(serverMatch.load())
        client.close()
    }

    @TestCase
    func case_datagram_interface(): Unit {
        let udp: DatagramSocket = UdpSocket(bindAt: 0)
        @Expect(udp.localAddress is SocketAddress)
        @Expect(udp.remoteAddress.isNone())
        udp.receiveTimeout = Some(Duration.second)
        @Expect(udp.receiveTimeout == Some(Duration.second))
        udp.close()
    }
}
