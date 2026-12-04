/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// EXEC: %compiler %cmp_opt -o %output %f
// RUN-EXEC: %run %run_opt %output %run_args | compare %f
// ASSERT: scan dgram 65536 send ok
// ASSERT: scan dgram 65536 recv ok
// ASSERT: scan 65537 send threw ok
// ASSERT: scan 65537 sendTo threw ok

/*
 * Test description: a datagram socket treats each send invocation as one
 * atomic packet. A 65536-byte datagram (exactly the internal single-send
 * limit) must be delivered as a single intact packet; the receive path must
 * not truncate it (the read buffer used to be one byte smaller than the
 * write buffer, silently dropping the last byte). Payloads larger than the
 * limit must fail up front with a clear error instead of being silently
 * split into multiple packets by the stream-style write loop.
 * Test API: public func send(payload: Array<Byte>): Unit (UnixDatagramSocket)
 *           public func sendTo(recipient: SocketAddress, payload: Array<Byte>): Unit
 */

internal import std.net.*
internal import std.time.*
internal import std.sync.*
internal import std.fs.*
internal import std.random.*
internal import std.process.*

func createTempFile(): String {
    let tempDir: Path = Process.current.tempDirectory
    let index: String = Random().nextUInt64().toString()
    return tempDir.join("tmp${index}").toString()
}

var receiverReady = false

func checkTag(b: Array<Byte>, n: Int64, tag: UInt8): Bool {
    var i: Int64 = 0
    while (i < n) {
        if (b[i] != tag) {
            return false
        }
        i += 1
    }
    return true
}

func runReceiver(socketPath: String): Unit {
    try {
        try (r = UnixDatagramSocket(bindAt: socketPath)) {
            r.bind()
            r.receiveTimeout = Duration.second * 30
            receiverReady = true
            let b = Array<Byte>(131072, repeat: 0)
            let (_, n) = r.receiveFrom(b)
            if (n == 65536 && checkTag(b, n, 1u8)) {
                println("dgram 65536 recv ok")
            } else {
                println("dgram 65536 recv FAIL: got ${n} bytes, intact=${checkTag(b, if (n < 0) { 0 } else { n }, 1u8)}")
            }
        }
    } catch (e: Exception) {
        println("receiver error: ${e.message}")
    }
}

func runSender(socketPath: String): Unit {
    try {
        try (s = UnixDatagramSocket(bindAt: createTempFile())) {
            s.bind()
            s.connect(socketPath)
            try {
                s.send(Array<Byte>(65536, repeat: 1u8))
                println("dgram 65536 send ok")
            } catch (e: Exception) {
                println("dgram 65536 send FAIL: ${e.message}")
            }
            try {
                s.send(Array<Byte>(65537, repeat: 2u8))
                println("65537 send FAIL: no exception, payload would be split")
            } catch (e: SocketException) {
                println("65537 send threw ok")
            }
            try {
                s.sendTo(UnixSocketAddress(socketPath), Array<Byte>(65537, repeat: 2u8))
                println("65537 sendTo FAIL: no exception, payload would be split")
            } catch (e: SocketException) {
                println("65537 sendTo threw ok")
            }
        }
    } catch (e: Exception) {
        println("sender error: ${e.message}")
    }
}

main(): Int64 {
    let recvPath = createTempFile()
    let f = spawn {
        runReceiver(recvPath)
    }
    var spins = 0
    while (!receiverReady && spins < 500) {
        sleep(Duration.millisecond * 10)
        spins += 1
    }
    runSender(recvPath)
    try {
        f.get()
    } catch (e: Exception) {
        println("receiver thread error: ${e.message}")
    }
    return 0
}
