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

/* Slightly larger than the combined client send buffer and peer receive
 * window (~4.6KB): still enters the slow path, but drains quickly. */
const WRITE_FAST_SIZE: Int64 = 65536

/* Upper bound for waiting until a peer server publishes its port. */
const PORT_WAIT_MS: Int64 = 5000

/* Spin-waits until the peer server has bound and published its port (aligned
 * with tcp_connection_with_atomic.cj), bounded so a dead server fails fast
 * instead of hanging the test. */
func waitPortReady(port: AtomicUInt16): Bool {
    var waited: Int64 = 0
    while (port.load() == 0) {
        if (waited >= PORT_WAIT_MS) {
            return false
        }
        sleep(Duration.millisecond * 10)
        waited += 10
    }
    return true
}

/* Writes `buffer` on `socket` under a watchdog: if the write has not finished
 * within `limitMs`, the socket is force-closed so a hung write (e.g. the
 * fresh-timeout-per-EAGAIN bug regression) fails promptly with a FAIL marker
 * instead of blocking until the framework timeout.
 * Returns the elapsed time when SocketTimeoutException was thrown as expected,
 * or None when the write completed or failed in any other way. */
func writeExpectTimeout(socket: TcpSocket, buffer: Array<Byte>, limitMs: Int64): ?Duration {
    let done = AtomicBool(false)
    let watchdog = spawn {
        var waited: Int64 = 0
        while (!done.load() && waited < limitMs) {
            sleep(Duration.millisecond * 50)
            waited += 50
        }
        if (!done.load()) {
            try {
                socket.close()
            } catch (_: Exception) {
            }
        }
    }
    let start = MonoTime.now()
    var elapsed: ?Duration = None
    try {
        socket.write(buffer)
    } catch (e: SocketTimeoutException) {
        elapsed = MonoTime.now() - start
    } catch (e: Exception) {
        // The watchdog force-closed the socket: the write hung, report failure.
    }
    done.store(true)
    watchdog.get()
    return elapsed
}

/* Peer that reads only 64 bytes every 100 ms: the write keeps making tiny
 * progress, so with a fresh timeout per EAGAIN wait it would never time out.
 * Stops after SERVER_LIFETIME_S: once the client write has timed out, the
 * kernel may still hold orphaned data for it; without the cap the server
 * would drain it at 64 B/100 ms for minutes before seeing FIN, and joining
 * the server future would stall the test. Closing while data is unread
 * sends RST, which discards the orphan immediately. */
const SERVER_LIFETIME_S: Int64 = 5

func runSlowDrainServer(port: AtomicUInt16) {
    try (serverSocket = TcpServerSocket(bindAt: 0)) {
        serverSocket.bind()
        port.store((serverSocket.localAddress as IPSocketAddress)?.port ?? 0)
        try (client = serverSocket.accept()) {
            client.receiveBufferSize = 2304
            let buf = Array<Byte>(64, repeat: 0)
            let start = MonoTime.now()
            while (MonoTime.now() - start < Duration.second * SERVER_LIFETIME_S) {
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
    let fSlow = spawn {
        runSlowDrainServer(portSlow)
    }
    let fStuck = spawn {
        runStuckServer(portStuck)
    }
    let fFast = spawn {
        runFastServer(portFast, WRITE_FAST_SIZE)
    }
    let readySlow = waitPortReady(portSlow)
    let readyStuck = waitPortReady(portStuck)
    let readyFast = waitPortReady(portFast)

    // Scenario 1: slow-drain peer. The total duration of write() is capped by
    // writeTimeout, so SocketTimeoutException is thrown near the deadline.
    // This is the discriminating case: with the bug (a fresh timeout for every
    // EAGAIN wait) the write would never finish, the watchdog closes the
    // socket and a FAIL marker is printed instead.
    if (readySlow) {
        try (socket = TcpSocket("127.0.0.1", portSlow.load())) {
            socket.writeTimeout = Duration.millisecond * 500
            socket.sendBufferSize = 2304
            socket.connect()
            let buffer = Array<Byte>(WRITE_BIG_SIZE, repeat: 1)
            match (writeExpectTimeout(socket, buffer, 1000)) {
                case Some(elapsed) =>
                    // Elapsed must sit near the deadline: not visibly earlier
                    // than it (premature timeout), and not 2x beyond it.
                    if (elapsed >= Duration.millisecond * 400 && elapsed < Duration.second) {
                        println("write_timeout_slow_drain_ok")
                    } else {
                        println("write_timeout_slow_drain_FAIL")
                    }
                case None => println("write_timeout_slow_drain_FAIL")
            }
        }
    } else {
        println("write_timeout_slow_drain_FAIL")
    }

    // Scenario 2: stuck peer. Guard rail: SocketTimeoutException is thrown
    // near writeTimeout even when the peer never reads at all.
    if (readyStuck) {
        try (socket = TcpSocket("127.0.0.1", portStuck.load())) {
            socket.writeTimeout = Duration.millisecond * 300
            socket.sendBufferSize = 2304
            socket.connect()
            let buffer = Array<Byte>(WRITE_BIG_SIZE, repeat: 1)
            match (writeExpectTimeout(socket, buffer, 600)) {
                case Some(elapsed) =>
                    if (elapsed >= Duration.millisecond * 200 && elapsed < Duration.millisecond * 600) {
                        println("write_timeout_stuck_ok")
                    } else {
                        println("write_timeout_stuck_FAIL")
                    }
                case None => println("write_timeout_stuck_FAIL")
            }
        }
    } else {
        println("write_timeout_stuck_FAIL")
    }

    // Scenario 3: fast peer. A write larger than the combined kernel buffers
    // must still succeed within the timeout without a spurious one (guards
    // against over-correction); the peer keeps reading meanwhile.
    if (readyFast) {
        try (socket = TcpSocket("127.0.0.1", portFast.load())) {
            socket.writeTimeout = Duration.second
            socket.sendBufferSize = 2304
            socket.connect()
            socket.write(Array<Byte>(WRITE_FAST_SIZE, repeat: 1))
            println("write_fast_ok")
        }
    } else {
        println("write_fast_FAIL")
    }

    fSlow.get()
    fStuck.get()
    fFast.get()

    return 0
}
