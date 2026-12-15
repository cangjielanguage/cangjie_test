/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// EXEC: %compiler %cmp_opt -o %output %f
// RUN-EXEC: %run %run_opt %output %run_args | compare %f
// ASSERT: scan write_timeout_slow_drain_ok
// ASSERT: scan write_timeout_stuck_ok
// ASSERT: scan write_fast_ok

// Tests that writeTimeout caps the total duration of a single write call
// instead of applying a fresh timeout to every EAGAIN wait.
// A peer that drains data slowly must not be able to extend a write call
// indefinitely (Slowloris DoS, issue #1645).

internal import std.net.*
internal import std.time.*
internal import std.sync.*

/* Large enough to exceed the client send buffer plus the peer initial receive
 * window, so the write actually hits EAGAIN and enters the slow path. */
const WRITE_BIG_SIZE: Int64 = 4194304
const WRITE_FAST_SIZE: Int64 = 32768

/* Peer that reads only 64 bytes every 100 ms: the write keeps making tiny
 * progress, so with a fresh timeout per EAGAIN wait it would never time out. */
func runSlowDrainServer(port: AtomicUInt16) {
    try (serverSocket = TcpServerSocket(bindAt: 0)) {
        serverSocket.bind()
        port.store((serverSocket.localAddress as IPSocketAddress)?.port ?? 0)
        try (client = serverSocket.accept()) {
            client.receiveBufferSize = 2304
            let buf = Array<Byte>(64, repeat: 0)
            while (true) {
                let n = client.read(buf)
                if (n <= 0) {
                    break
                }
                sleep(Duration.millisecond * 100)
            }
        }
    }
}

/* Peer that never reads while the client writes. */
func runStuckServer(port: AtomicUInt16) {
    try (serverSocket = TcpServerSocket(bindAt: 0)) {
        serverSocket.bind()
        port.store((serverSocket.localAddress as IPSocketAddress)?.port ?? 0)
        try (client = serverSocket.accept()) {
            sleep(Duration.second * 5)
        }
    }
}

/* Peer that drains the whole buffer as fast as possible. */
func runFastServer(port: AtomicUInt16, total: Int64) {
    try (serverSocket = TcpServerSocket(bindAt: 0)) {
        serverSocket.bind()
        port.store((serverSocket.localAddress as IPSocketAddress)?.port ?? 0)
        try (client = serverSocket.accept()) {
            let buf = Array<Byte>(4096, repeat: 0)
            var received: Int64 = 0
            while (received < total) {
                let n = client.read(buf)
                if (n <= 0) {
                    break
                }
                received += n
            }
        }
    }
}

main(): Int64 {
    let portSlow = AtomicUInt16(0)
    let portStuck = AtomicUInt16(0)
    let portFast = AtomicUInt16(0)
    spawn {
        runSlowDrainServer(portSlow)
    }
    spawn {
        runStuckServer(portStuck)
    }
    spawn {
        runFastServer(portFast, WRITE_FAST_SIZE)
    }
    sleep(Duration.millisecond * 500)

    // Scenario 1: slow-drain peer. The total duration of write() is capped by
    // writeTimeout, so SocketTimeoutException is thrown near the deadline.
    try (socket = TcpSocket("127.0.0.1", portSlow.load())) {
        socket.writeTimeout = Duration.millisecond * 500
        socket.sendBufferSize = 2304
        socket.connect()
        let buffer = Array<Byte>(WRITE_BIG_SIZE, repeat: 1)
        let start = MonoTime.now()
        try {
            socket.write(buffer)
            println("write_timeout_slow_drain_FAIL")
        } catch (e: SocketTimeoutException) {
            let elapsed = MonoTime.now() - start
            if (elapsed < Duration.second * 3) {
                println("write_timeout_slow_drain_ok")
            } else {
                println("write_timeout_slow_drain_FAIL")
            }
        }
    }

    // Scenario 2: stuck peer. SocketTimeoutException is thrown near writeTimeout.
    try (socket = TcpSocket("127.0.0.1", portStuck.load())) {
        socket.writeTimeout = Duration.millisecond * 300
        socket.sendBufferSize = 2304
        socket.connect()
        let start = MonoTime.now()
        try {
            socket.write(Array<Byte>(WRITE_BIG_SIZE, repeat: 1))
            println("write_timeout_stuck_FAIL")
        } catch (e: SocketTimeoutException) {
            let elapsed = MonoTime.now() - start
            if (elapsed < Duration.second * 2) {
                println("write_timeout_stuck_ok")
            } else {
                println("write_timeout_stuck_FAIL")
            }
        }
    }

    // Scenario 3: fast peer. A large write must still succeed without
    // a spurious timeout (guards against over-correction).
    try (socket = TcpSocket("127.0.0.1", portFast.load())) {
        socket.writeTimeout = Duration.second
        socket.sendBufferSize = 2304
        socket.connect()
        socket.write(Array<Byte>(WRITE_FAST_SIZE, repeat: 1))
        println("write_fast_ok")
    }

    return 0
}
