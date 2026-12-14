/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// EXEC: %compiler %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// EXEC: %run %run_opt %n.%suffix %run_utest_opt %run_args

import std.net.*
import std.sync.*
import std.time.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
class TestTcpKeepAliveUnconnected {
    // issue 1154: keepAlive set on an unconnected TcpSocket used to be silently
    // dropped (getter still returned None). SO_KEEPALIVE and the TCP keepalive
    // tuning options are legal on sockets that are not connected yet
    // (same as noDelay/linger/readTimeout), so setting must take effect.

    func someCfg(): SocketKeepAliveConfig {
        return SocketKeepAliveConfig(idle: Duration.second * 9, interval: Duration.second * 4, count: 7)
    }

    @TestCase
    func keepAliveSettableBeforeConnect(): Unit {
        try (socket = TcpSocket("127.0.0.1", 0)) {
            socket.keepAlive = Some(someCfg())
            let readBack = socket.keepAlive
            @Assert(readBack.isSome())
            @Assert(readBack.getOrThrow() == someCfg())
        }
    }

    @TestCase
    func keepAliveDisableBeforeConnect(): Unit {
        try (socket = TcpSocket("127.0.0.1", 0)) {
            socket.keepAlive = Some(someCfg())
            @Assert(socket.keepAlive.isSome())
            socket.keepAlive = None
            @Assert(socket.keepAlive.isNone())
        }
    }

    @TestCase
    func keepAliveAfterConnectStillWorks(): Unit {
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let serverTask = spawn {
            let server = TcpServerSocket(bindAt: 0)
            try {
                server.bind()
                portRef.store(Int64((server.localAddress as IPSocketAddress)?.port ?? 0))
                ready.dec()
                let conn = server.accept()
                sleep(Duration.millisecond * 300)
                conn.close()
            } finally {
                server.close()
            }
            done.dec()
        }
        ready.waitUntilZero()
        let port = UInt16(portRef.load())

        try (socket = TcpSocket("127.0.0.1", port)) {
            socket.connect()
            socket.keepAlive = Some(someCfg())
            let readBack = socket.keepAlive
            @Assert(readBack.isSome())
            @Assert(readBack.getOrThrow() == someCfg())
        }
        done.waitUntilZero()
        serverTask.get()
    }

    @TestCase
    func keepAliveSetBeforeConnectSurvivesConnect(): Unit {
        // the value configured before connect must stay readable after connect
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let serverTask = spawn {
            let server = TcpServerSocket(bindAt: 0)
            try {
                server.bind()
                portRef.store(Int64((server.localAddress as IPSocketAddress)?.port ?? 0))
                ready.dec()
                let conn = server.accept()
                sleep(Duration.millisecond * 300)
                conn.close()
            } finally {
                server.close()
            }
            done.dec()
        }
        ready.waitUntilZero()
        let port = UInt16(portRef.load())

        try (socket = TcpSocket("127.0.0.1", port)) {
            socket.keepAlive = Some(someCfg())
            socket.connect()
            let readBack = socket.keepAlive
            @Assert(readBack.isSome())
            @Assert(readBack.getOrThrow() == someCfg())
        }
        done.waitUntilZero()
        serverTask.get()
    }
}
