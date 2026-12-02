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

// TcpServerSocket / TcpSocket basic loopback communication:
// bind/accept/connect/read/write/close/isClosed, localAddress/remoteAddress,
// both TcpSocket inits, accept with timeout, large payload transfer.
@Test
public class Test_TcpCommunication {

    // Case 1: echo round trip via TcpSocket(String, UInt16), verify addresses and close state.
    @TestCase
    func case_echo_basic(): Unit {
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let serverGot = AtomicInt64(-1)
        let serverTask = spawn {
            let server = TcpServerSocket(bindAt: 0)
            server.reuseAddress = true
            try {
                server.bind()
                portRef.store(Int64(saPort(server.localAddress)))
                ready.dec()
                let conn = server.accept()
                serverGot.store(Int64(saPort(conn.remoteAddress)))
                let buf = Array<Byte>(64, repeat: 0)
                let n = conn.read(buf)
                conn.write(buf[0..n])
                conn.close()
            } finally {
                server.close()
            }
            done.dec()
        }
        ready.waitUntilZero()
        let port = UInt16(portRef.load())

        let client = TcpSocket("127.0.0.1", port)
        client.connect()
        @Expect(!client.isClosed())
        @Expect(saPort(client.localAddress) > 0)
        @Expect(client.remoteAddress == IPSocketAddress(IPAddress.parse("127.0.0.1"), port))
        client.write("hello cangjie tcp".toArray())
        let rbuf = Array<Byte>(64, repeat: 0)
        let rn = client.read(rbuf)
        @Expect(String.fromUtf8(rbuf[0..rn]) == "hello cangjie tcp")
        let clientPort = saPort(client.localAddress)
        client.close()
        @Expect(client.isClosed())
        done.waitUntilZero()
        serverTask.get()
        @Expect(serverGot.load() == Int64(clientPort))
    }

    // Case 2: TcpSocket(SocketAddress) init + accept(timeout) + interface conformance.
    @TestCase
    func case_init_by_socket_address(): Unit {
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let serverEchoOk = AtomicBool(false)
        let serverTask = spawn {
            let server = TcpServerSocket(bindAt: 0)
            try {
                server.bind()
                portRef.store(Int64(saPort(server.localAddress)))
                ready.dec()
                let conn = server.accept(timeout: Some(Duration.second * 5))
                let buf = Array<Byte>(16, repeat: 0)
                let n = conn.read(buf)
                serverEchoOk.store(n == 3 && buf[0] == 7 && buf[1] == 8 && buf[2] == 9)
                conn.write(buf[0..n])
                conn.close()
            } finally {
                server.close()
            }
            done.dec()
        }
        ready.waitUntilZero()
        let port = UInt16(portRef.load())

        let sockAddr: SocketAddress = IPSocketAddress("127.0.0.1", port)
        let client = TcpSocket(sockAddr)
        client.connect()
        client.write([7, 8, 9])
        let rbuf = Array<Byte>(16, repeat: 0)
        let rn = client.read(rbuf)
        @Expect(rn == 3 && rbuf[0] == 7 && rbuf[1] == 8 && rbuf[2] == 9)
        client.close()
        done.waitUntilZero()
        serverTask.get()
        @Expect(serverEchoOk.load())
    }

    // Case 3: 64KB payload transfer in chunks, bidirectional integrity.
    @TestCase
    func case_large_payload(): Unit {
        const TOTAL: Int64 = 65536
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let serverTotal = AtomicInt64(-1)
        let serverMatch = AtomicBool(false)
        let serverTask = spawn {
            let server = TcpServerSocket(bindAt: 0)
            try {
                server.bind()
                portRef.store(Int64(saPort(server.localAddress)))
                ready.dec()
                let conn = server.accept()
                conn.readTimeout = Some(Duration.second * 10)
                var received = Array<Byte>(TOTAL, repeat: 0)
                var total: Int64 = 0
                let chunk = Array<Byte>(8192, repeat: 0)
                while (total < TOTAL) {
                    let n = conn.read(chunk)
                    if (n <= 0) { break }
                    for (i in 0..n) { received[total + i] = chunk[i] }
                    total += n
                }
                serverTotal.store(total)
                var patternOk = true
                for (i in 0..TOTAL) {
                    if (received[i] != Byte(i % 251)) { patternOk = false; break }
                }
                serverMatch.store(patternOk)
                conn.write(received)
                conn.close()
            } finally {
                server.close()
            }
            done.dec()
        }
        ready.waitUntilZero()
        let port = UInt16(portRef.load())

        let client = TcpSocket("127.0.0.1", port)
        client.connect()
        client.writeTimeout = Some(Duration.second * 10)
        client.readTimeout = Some(Duration.second * 10)
        var payload = Array<Byte>(TOTAL, repeat: 0)
        for (i in 0..TOTAL) { payload[i] = Byte(i % 251) }
        client.write(payload)
        var echoed = Array<Byte>(TOTAL, repeat: 0)
        var got: Int64 = 0
        let rbuf = Array<Byte>(8192, repeat: 0)
        while (got < TOTAL) {
            let n = client.read(rbuf)
            if (n <= 0) { break }
            for (i in 0..n) { echoed[got + i] = rbuf[i] }
            got += n
        }
        client.close()
        done.waitUntilZero()
        serverTask.get()
        @Expect(serverTotal.load() == TOTAL)
        @Expect(serverMatch.load())
        @Expect(got == TOTAL)
        var echoOk = true
        for (i in 0..TOTAL) {
            if (echoed[i] != Byte(i % 251)) { echoOk = false; break }
        }
        @Expect(echoOk)
    }

    // Case 4: interface conformance - TcpSocket/StreamingSocket, TcpServerSocket/ServerSocket.
    // Unconnected localAddress throws SocketException "Socket is not bound" per doc.
    @TestCase
    func case_interface_types(): Unit {
        let client = TcpSocket("127.0.0.1", 0)
        @Expect(client is StreamingSocket)
        let ss: StreamingSocket = client
        @Expect(ss.readTimeout == None)
        ss.readTimeout = Some(Duration.second)
        @Expect(ss.readTimeout == Some(Duration.second))
        var notBound = false
        try {
            let _ = ss.localAddress
        } catch (e: SocketException) {
            notBound = true
        }
        @Expect(notBound)
        client.close()

        let server: ServerSocket = TcpServerSocket(bindAt: 0)
        @Expect(!server.isClosed())
        server.close()
        @Expect(server.isClosed())
    }
}
