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

foreign {
    func free(ptr: CPointer<Unit>): Unit
    func malloc(size: UIntNative): CPointer<Unit>
}

@When[os == "Windows"]
func isWindows(): Bool { true }
@When[os != "Windows"]
func isWindows(): Bool { false }

func trunc(s: String, n: Int64): String {
    return if (s.size <= n) { s } else { s[0..n] }
}

@Test
public class Test_TcpSockoptPorted {

    @TestCase
    func case_keep_opts_raw_identity(): Unit {
        let u = TcpSocket("127.0.0.1", 0)
        u.setSocketOptionIntNative(OptionLevel.TCP, OptionName.TCP_KEEPIDLE, 30)
        @Expect(u.getSocketOptionIntNative(OptionLevel.TCP, OptionName.TCP_KEEPIDLE) == 30)
        u.setSocketOptionIntNative(OptionLevel.TCP, OptionName.TCP_KEEPINTVL, 4)
        @Expect(u.getSocketOptionIntNative(OptionLevel.TCP, OptionName.TCP_KEEPINTVL) == 4)
        u.setSocketOptionIntNative(OptionLevel.TCP, OptionName.TCP_KEEPCNT, 5)
        @Expect(u.getSocketOptionIntNative(OptionLevel.TCP, OptionName.TCP_KEEPCNT) == 5)
        u.close()

        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let serverTask = spawn {
            let server = TcpServerSocket(bindAt: 0)
            try {
                server.bind()
                portRef.store(Int64((server.localAddress as IPSocketAddress).getOrThrow().port))
                ready.dec()
                let conn = server.accept(timeout: Some(Duration.second * 3))
                conn.close()
            } catch (e: Exception) {
                println("[case_keep_opts_raw_identity] server: ${trunc("${e}", 50)}")
            } finally {
                server.close()
                done.dec()
            }
        }
        ready.waitUntilZero()
        let client = TcpSocket("127.0.0.1", UInt16(portRef.load()))
        client.connect(timeout: Some(Duration.second * 2))
        client.setSocketOptionIntNative(OptionLevel.TCP, OptionName.TCP_KEEPIDLE, 9)
        @Expect(client.getSocketOptionIntNative(OptionLevel.TCP, OptionName.TCP_KEEPIDLE) == 9)
        client.setSocketOptionIntNative(OptionLevel.TCP, OptionName.TCP_KEEPINTVL, 4)
        @Expect(client.getSocketOptionIntNative(OptionLevel.TCP, OptionName.TCP_KEEPINTVL) == 4)
        client.setSocketOptionIntNative(OptionLevel.TCP, OptionName.TCP_KEEPCNT, 7)
        @Expect(client.getSocketOptionIntNative(OptionLevel.TCP, OptionName.TCP_KEEPCNT) == 7)
        client.close()
        done.waitUntilZero()
        serverTask.get()
    }

    @TestCase
    func case_keepalive_config_reaches_os(): Unit {
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let serverTask = spawn {
            let server = TcpServerSocket(bindAt: 0)
            try {
                server.bind()
                portRef.store(Int64((server.localAddress as IPSocketAddress).getOrThrow().port))
                ready.dec()
                let conn = server.accept(timeout: Some(Duration.second * 3))
                conn.close()
            } catch (e: Exception) {
                println("[case_keepalive_config_reaches_os] server: ${trunc("${e}", 50)}")
            } finally {
                server.close()
                done.dec()
            }
        }
        ready.waitUntilZero()
        let client = TcpSocket("127.0.0.1", UInt16(portRef.load()))
        client.connect(timeout: Some(Duration.second * 2))
        client.keepAlive = Some(SocketKeepAliveConfig(idle: Duration.second * 9, interval: Duration.second * 4, count: 7))
        let back = client.keepAlive
        @Expect(back.isSome())
        @Expect(back.getOrThrow().idle == Duration.second * 9)
        @Expect(back.getOrThrow().interval == Duration.second * 4)
        @Expect(back.getOrThrow().count == 7)
        @Expect(client.getSocketOptionBool(OptionLevel.SOCKET, OptionName.SO_KEEPALIVE))
        if (!isWindows()) {
            // Windows runtime only configures SO_KEEPALIVE; raw TCP_KEEP* options are platform-dependent.
            @Expect(client.getSocketOptionIntNative(OptionLevel.TCP, OptionName.TCP_KEEPIDLE) == 9)
            @Expect(client.getSocketOptionIntNative(OptionLevel.TCP, OptionName.TCP_KEEPINTVL) == 4)
            @Expect(client.getSocketOptionIntNative(OptionLevel.TCP, OptionName.TCP_KEEPCNT) == 7)
        }
        client.close()
        done.waitUntilZero()
        serverTask.get()
    }

    @TestCase
    func case_keepalive_validation(): Unit {
        let client = TcpSocket("127.0.0.1", 0)
        var threwIdle = false
        try {
            client.keepAlive = Some(SocketKeepAliveConfig(idle: Duration.second * (-1), interval: Duration.second * 1, count: 5))
        } catch (e: IllegalArgumentException) {
            threwIdle = true
        }
        @Expect(threwIdle)
        var threwInterval = false
        try {
            client.keepAlive = Some(SocketKeepAliveConfig(idle: Duration.second * 1, interval: Duration.second * (-1), count: 5))
        } catch (e: IllegalArgumentException) {
            threwInterval = true
        }
        @Expect(threwInterval)
        var zeroAccepted = false
        try {
            client.keepAlive = Some(SocketKeepAliveConfig(idle: Duration.Zero, interval: Duration.Zero, count: 0))
            zeroAccepted = true
        } catch (e: Exception) {
            zeroAccepted = false
        }
        @Expect(zeroAccepted)
        client.close()
    }

    @TestCase
    func case_so_error_healthy(): Unit {
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let serverTask = spawn {
            let server = TcpServerSocket(bindAt: 0)
            try {
                server.bind()
                portRef.store(Int64((server.localAddress as IPSocketAddress).getOrThrow().port))
                ready.dec()
                let conn = server.accept(timeout: Some(Duration.second * 3))
                conn.close()
            } catch (e: Exception) {
                println("[case_so_error_healthy] server: ${trunc("${e}", 50)}")
            } finally {
                server.close()
                done.dec()
            }
        }
        ready.waitUntilZero()
        let client = TcpSocket("127.0.0.1", UInt16(portRef.load()))
        client.connect(timeout: Some(Duration.second * 2))
        @Expect(client.getSocketOptionIntNative(OptionLevel.SOCKET, OptionName.SO_ERROR) == 0)
        client.close()
        done.waitUntilZero()
        serverTask.get()
    }

    @TestCase
    func case_misc_bool_opts_roundtrip(): Unit {
        let client = TcpSocket("127.0.0.1", 0)
        for (name in [OptionName.SO_OOBINLINE]) {
            client.setSocketOptionIntNative(OptionLevel.SOCKET, name, 1)
            @Expect(client.getSocketOptionBool(OptionLevel.SOCKET, name))
            client.setSocketOptionIntNative(OptionLevel.SOCKET, name, 0)
            @Expect(!client.getSocketOptionBool(OptionLevel.SOCKET, name))
        }
        if (!isWindows()) {
            // Windows keeps SO_DONTROUTE set after writing 0; observed with a wine Winsock probe.
            client.setSocketOptionIntNative(OptionLevel.SOCKET, OptionName.SO_DONTROUTE, 1)
            @Expect(client.getSocketOptionBool(OptionLevel.SOCKET, OptionName.SO_DONTROUTE))
            client.setSocketOptionIntNative(OptionLevel.SOCKET, OptionName.SO_DONTROUTE, 0)
            @Expect(!client.getSocketOptionBool(OptionLevel.SOCKET, OptionName.SO_DONTROUTE))
        }
        client.close()
    }

    @TestCase
    func case_ip_level_opts(): Unit {
        let client = TcpSocket("127.0.0.1", 0)
        client.setSocketOptionIntNative(OptionLevel.IP, OptionName.IP_TTL, 37)
        @Expect(client.getSocketOptionIntNative(OptionLevel.IP, OptionName.IP_TTL) == 37)
        client.setSocketOptionIntNative(OptionLevel.IP, OptionName.IP_TOS, 96)
        @Expect(client.getSocketOptionIntNative(OptionLevel.IP, OptionName.IP_TOS) == 96)
        var threw = false
        try {
            client.setSocketOptionIntNative(OptionLevel.IP, OptionName.IP_HDRINCL, 1)
        } catch (e: SocketException) {
            threw = true
        }
        @Expect(threw)
        client.close()
    }

    @TestCase
    func case_linger_struct_crosscheck(): Unit {
        if (!isWindows()) { return } // struct linger layout differs on POSIX
        let client = TcpSocket("127.0.0.1", 0)
        client.linger = Some(Duration.second * 3)
        unsafe {
            let p = malloc(sizeOf<Int32>())
            let int32Ptr = CPointer<Int32>(p)
            let lenArray = Array<UIntNative>(1, repeat: sizeOf<Int32>())
            let lenPtr = acquireArrayRawData(lenArray)
            try {
                client.getSocketOption(OptionLevel.SOCKET, OptionName.SO_LINGER, CPointer(int32Ptr), lenPtr.pointer)
                let raw = int32Ptr.read()
                let onoff = raw & 0xFFFF
                let secs = (raw >> 16) & 0xFFFF
                @Expect(onoff == 1)
                @Expect(secs == 3)
            } finally {
                free(p)
                releaseArrayRawData(lenPtr)
            }
        }
        client.close()
    }

    @TestCase
    func case_timeout_opts_raw_vs_property(): Unit {
        if (!isWindows()) { return } // POSIX SO_RCVTIMEO expects timeval, not milliseconds
        let client = TcpSocket("127.0.0.1", 0)
        client.setSocketOptionIntNative(OptionLevel.SOCKET, OptionName.SO_RCVTIMEO, 3000)
        @Expect(client.getSocketOptionIntNative(OptionLevel.SOCKET, OptionName.SO_RCVTIMEO) == 3000)
        client.setSocketOptionIntNative(OptionLevel.SOCKET, OptionName.SO_SNDTIMEO, 5000)
        @Expect(client.getSocketOptionIntNative(OptionLevel.SOCKET, OptionName.SO_SNDTIMEO) == 5000)
        @Expect(client.readTimeout == None)
        @Expect(client.writeTimeout == None)
        client.close()
    }

    @TestCase
    func case_rcvbuf_tiny_verbatim(): Unit {
        let client = TcpSocket("127.0.0.1", 0)
        let tiny: Array<Int64> = [1, 2, 4]
        for (v in tiny) {
            client.receiveBufferSize = v
            let raw = client.getSocketOptionIntNative(OptionLevel.SOCKET, OptionName.SO_RCVBUF)
            @Expect(raw > 0)
            @Expect(client.receiveBufferSize == Int64(raw))
        }
        client.close()
    }

    @TestCase
    func case_accept_inheritance(): Unit {
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let serverTask = spawn {
            let server = TcpServerSocket(bindAt: 0)
            try {
                server.bind()
                server.setSocketOptionBool(OptionLevel.SOCKET, OptionName.SO_KEEPALIVE, true)
                server.setSocketOptionIntNative(OptionLevel.TCP, OptionName.TCP_NODELAY, 1)
                server.setSocketOptionIntNative(OptionLevel.SOCKET, OptionName.SO_RCVBUF, 32768)
                server.setSocketOptionIntNative(OptionLevel.SOCKET, OptionName.SO_DONTROUTE, 1)
                portRef.store(Int64((server.localAddress as IPSocketAddress).getOrThrow().port))
                ready.dec()
                let conn = server.accept(timeout: Some(Duration.second * 3))
                conn.close()
            } catch (e: Exception) {
                println("[case_accept_inheritance] server: ${trunc("${e}", 50)}")
            } finally {
                server.close()
                done.dec()
            }
        }
        ready.waitUntilZero()
        let client = TcpSocket("127.0.0.1", UInt16(portRef.load()))
        client.connect(timeout: Some(Duration.second * 2))
        @Expect(client.noDelay)
        @Expect(!client.getSocketOptionBool(OptionLevel.SOCKET, OptionName.SO_KEEPALIVE))
        if (!isWindows()) {
            @Expect(!client.getSocketOptionBool(OptionLevel.SOCKET, OptionName.SO_DONTROUTE))
        }
        @Expect(client.keepAlive == None)
        client.close()
        done.waitUntilZero()
        serverTask.get()
    }

    @TestCase
    func case_keepalive_config_accepted_conn(): Unit {
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let serverTask = spawn {
            let server = TcpServerSocket(bindAt: 0)
            try {
                server.bind()
                portRef.store(Int64((server.localAddress as IPSocketAddress).getOrThrow().port))
                ready.dec()
                let conn = server.accept(timeout: Some(Duration.second * 3))
                conn.keepAlive = Some(SocketKeepAliveConfig(idle: Duration.second * 9, interval: Duration.second * 4, count: 7))
                let back = conn.keepAlive
                @Expect(back.isSome())
                @Expect(back.getOrThrow().idle == Duration.second * 9)
                @Expect(conn.getSocketOptionBool(OptionLevel.SOCKET, OptionName.SO_KEEPALIVE))
                if (!isWindows()) {
                    // Windows runtime only configures SO_KEEPALIVE; raw TCP_KEEP* options are platform-dependent.
                    @Expect(conn.getSocketOptionIntNative(OptionLevel.TCP, OptionName.TCP_KEEPIDLE) == 9)
                    @Expect(conn.getSocketOptionIntNative(OptionLevel.TCP, OptionName.TCP_KEEPINTVL) == 4)
                    @Expect(conn.getSocketOptionIntNative(OptionLevel.TCP, OptionName.TCP_KEEPCNT) == 7)
                }
                conn.close()
            } catch (e: Exception) {
                println("[case_keepalive_config_accepted_conn] server: ${trunc("${e}", 50)}")
            } finally {
                server.close()
                done.dec()
            }
        }
        ready.waitUntilZero()
        let client = TcpSocket("127.0.0.1", UInt16(portRef.load()))
        client.connect(timeout: Some(Duration.second * 2))
        client.close()
        done.waitUntilZero()
        serverTask.get()
    }

    @TestCase
    func case_sndbuf_tiny_verbatim(): Unit {
        let client = TcpSocket("127.0.0.1", 0)
        for (v in [1, 2, 4]) {
            client.sendBufferSize = v
            @Expect(client.sendBufferSize > 0)
        }
        client.close()
    }
}
