/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// EXEC: %compiler %cmp_opt -o %output %f
// RUN-EXEC: %run %run_opt %output %run_args | compare %f
// ASSERT: scan 65535 drained ok
// ASSERT: scan 65536 drained ok
// ASSERT: scan 70000 drained ok

/*
 * Test description: UnixSocket.write must deliver payloads crossing the
 * internal write-chunk boundary (65536 bytes) completely and intact.
 * Payloads of 65536 bytes or more previously failed with
 * "Failed to write data: socket copy error." and delivered no bytes to
 * the peer, because the UNIX/UDP write buffer was one byte smaller than
 * the chunk size used by the write loop.
 * Test API: public func write(buffer: Array<Byte>): Unit (StreamingSocket)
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

func drainClient(client: UnixSocket, expectedSize: Int64, expectedTag: UInt8): Unit {
    client.readTimeout = Duration.second * 30
    let b = Array<UInt8>(65536, repeat: 0)
    var total: Int64 = 0
    var intact = true
    while (true) {
        let n = client.read(b)
        if (n <= 0) {
            break
        }
        var j: Int64 = 0
        while (j < n) {
            if (b[j] != expectedTag) {
                intact = false
                j = n
            } else {
                j += 1
            }
        }
        total += n
    }
    if (total == expectedSize && intact) {
        println("${expectedSize} drained ok")
    } else {
        println("${expectedSize} drained FAIL: got ${total} bytes, intact=${intact}")
    }
}

func runServer(socketPath: String): Unit {
    try (serverSocket = UnixServerSocket(bindAt: socketPath)) {
        serverSocket.bind()
        try (client = serverSocket.accept()) {
            drainClient(client, 65535, 1u8)
        }
        try (client = serverSocket.accept()) {
            drainClient(client, 65536, 2u8)
        }
        try (client = serverSocket.accept()) {
            drainClient(client, 70000, 3u8)
        }
    }
}

func writePayload(socketPath: String, size: Int64, tag: UInt8): Unit {
    try (socket = UnixSocket(socketPath)) {
        socket.connect(timeout: Duration.second * 10)
        socket.writeTimeout = Duration.second * 30
        socket.write(Array<Byte>(size, repeat: tag))
    }
}

main(): Int64 {
    let socketPath = createTempFile()
    let f = spawn {
        runServer(socketPath)
    }
    sleep(Duration.second)

    try {
        writePayload(socketPath, 65535, 1u8)
    } catch (e: Exception) {
        println("65535 write FAIL: ${e.message}")
    }
    try {
        writePayload(socketPath, 65536, 2u8)
    } catch (e: Exception) {
        println("65536 write FAIL: ${e.message}")
    }
    try {
        writePayload(socketPath, 70000, 3u8)
    } catch (e: Exception) {
        println("70000 write FAIL: ${e.message}")
    }

    try {
        f.get()
    } catch (e: Exception) {
        println("server error: ${e.message}")
    }
    return 0
}
