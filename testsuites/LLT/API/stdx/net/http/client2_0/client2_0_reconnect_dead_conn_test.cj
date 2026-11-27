/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// DEPENDENCE: ../../tls/files
// DEPENDENCE: ../../../../asan
// DEPENDENCE: ../config
// EXEC: %compiler %import-cangjie-stdx  %cmp_opt %compile_lib_opt asan/asanGC.cj -o asan.%middle
// EXEC: %compiler %import-cangjie-stdx  %cmp_opt %compile_lib_opt config/tlsconfig.cj -o tlsconfig.%middle
// EXEC: %compiler %import-cangjie-stdx  %cmp_opt %f asan.%middle tlsconfig.%middle -o %output %cmp_utest_opt
// RUN-EXEC-PIPE-0: %set_stdx_path %run %run_opt %output %run_utest_opt %run_args 2>&1

/*
 * Test description:
 *      Test that HttpClient2 transparently reconnects when a pooled h2
 *      connection dies on the server side (issue #1119): after the server
 *      closes the connection gracefully (GOAWAY) or abruptly and restarts
 *      on the same port, the next idempotent request must succeed on a
 *      fresh connection instead of failing with "Connection closed." or
 *      "Stream closed."
 *      Also test that a streaming request body consumed by a previous send
 *      attempt is fully replayed on the retried request (no silent body
 *      truncation).
 * Test API:
 *      public func get(url: String): HttpResponse
 *      public func send(request: HttpRequest): HttpResponse
 */
package tests.client2_0

import stdx.net.http.*
import stdx.log.*
import std.time.*
import std.io.*
import std.collection.ArrayList
import std.sync.*
import std.unittest.*
import std.unittest.testmacro.*
import {asan.*, tlsconfig.*}

// deterministic pattern stream: byte i has value (i % 251) + 1
class H2DeadConnPatternStream <: InputStream {
    var pos: Int64 = 0
    let total: Int64
    init(total: Int64) {
        this.total = total
    }
    public func read(buf: Array<UInt8>): Int64 {
        if (pos >= total) {
            return 0
        }
        let n = min(Int64(buf.size), total - pos)
        for (i in 0..n) {
            buf[i] = UInt8((Int64(pos + i) % 251) + 1)
        }
        pos += n
        return n
    }
}

// bytes received by the restarted server for the /upload path
let uploadedBody = ArrayList<UInt8>()
let uploadedLock = Mutex()
let uploadedRecording = AtomicBool(false)

func readAllBytes(stream: InputStream): Array<UInt8> {
    let buffer = ArrayList<UInt8>()
    let chunk = Array<UInt8>(4096, repeat: 0)
    while (true) {
        let n = stream.read(chunk)
        if (n == 0) {
            break
        }
        buffer.add(all: chunk[..n])
    }
    return buffer.toArray()
}

func readAllBody(stream: InputStream): String {
    return String.fromUtf8(readAllBytes(stream))
}

func startH2DeadConnServer(port: UInt16): Server {
    let server = ServerBuilder().addr("127.0.0.1").port(port).tlsConfig(serverConfig()).build()
    server.distributor.register("/req", { ctx =>
        let seq = ctx.request.headers.getFirst("x-seq") ?? "none"
        ctx.responseBuilder.body("resp-${seq}")
    })
    server.distributor.register("/upload", { ctx =>
        let body = readAllBytes(ctx.request.body)
        synchronized(uploadedLock) {
            if (uploadedRecording.load()) {
                uploadedBody.add(all: body)
            }
        }
        ctx.responseBuilder.body("len=${body.size}")
    })
    spawn { server.serve() }
    while (server.port == 0) { sleep(Duration.millisecond) }
    return server
}

func newH2DeadConnClient(): Client {
    let client = ClientBuilder().tlsConfig(clientConfig())
        .readTimeout(10 * Duration.second).build()
    client.logger.level = LogLevel.OFF
    return client
}

@Test
class TestH2DeadConnTransparentRetry {

    /*
     * server closes the connection gracefully (GOAWAY + close_notify) and
     * restarts on the same port: the next GET must transparently reconnect
     */
    @TestCase
    func stalePooledConnRetriedAfterGracefulClose(): Unit {
        let client = newH2DeadConnClient()
        let server = startH2DeadConnServer(0)
        let port = server.port
        let resp1 = client.get("https://127.0.0.1:${port}/req")
        @Assert(resp1.status == 200)
        @Assert(readAllBody(resp1.body) == "resp-none")

        server.closeGracefully()
        sleep(Duration.millisecond * 300)

        // restart on the same port, the pooled connection is now dead
        let newServer = startH2DeadConnServer(port)
        sleep(Duration.millisecond * 300)
        let resp2 = client.get("https://127.0.0.1:${port}/req")
        @Assert(resp2.status == 200)
        @Assert(readAllBody(resp2.body) == "resp-none")
        client.close()
        newServer.close()
        asanGC()
    }

    /*
     * server closes the connection abruptly (no GOAWAY, no close_notify)
     * and restarts on the same port: the next GET must transparently
     * reconnect instead of failing with "Stream closed."
     */
    @TestCase
    func stalePooledConnRetriedAfterAbruptClose(): Unit {
        let client = newH2DeadConnClient()
        let server = startH2DeadConnServer(0)
        let port = server.port
        let resp1 = client.get("https://127.0.0.1:${port}/req")
        @Assert(resp1.status == 200)
        @Assert(readAllBody(resp1.body) == "resp-none")

        server.close()
        sleep(Duration.millisecond * 300)

        let newServer = startH2DeadConnServer(port)
        sleep(Duration.millisecond * 300)
        let resp2 = client.get("https://127.0.0.1:${port}/req")
        @Assert(resp2.status == 200)
        @Assert(readAllBody(resp2.body) == "resp-none")
        client.close()
        newServer.close()
        asanGC()
    }

    /*
     * a streaming request body consumed by the first send must be fully
     * replayed when the request is transparently retried on a fresh engine:
     * the restarted server receives the complete body, byte for byte
     */
    @TestCase
    func streamingBodyFullyReplayedOnRetry(): Unit {
        let client = newH2DeadConnClient()
        let server = startH2DeadConnServer(0)
        let port = server.port
        let total: Int64 = 256 * 1024
        let req = HttpRequestBuilder().put()
            .url("https://127.0.0.1:${port}/upload")
            .body(H2DeadConnPatternStream(total))
            .build()
        let resp1 = client.send(req)
        @Assert(resp1.status == 200)
        @Assert(readAllBody(resp1.body) == "len=${total}")

        server.closeGracefully()
        sleep(Duration.millisecond * 300)
        let newServer = startH2DeadConnServer(port)
        sleep(Duration.millisecond * 300)

        // only record what the restarted server receives for the retry
        synchronized(uploadedLock) {
            uploadedBody.clear()
            uploadedRecording.store(true)
        }
        let resp2 = client.send(req)
        @Assert(resp2.status == 200)
        @Assert(readAllBody(resp2.body) == "len=${total}")
        synchronized(uploadedLock) {
            @Assert(Int64(uploadedBody.size) == total)
            var matched = true
            for (i in 0..total) {
                if (uploadedBody[i] != UInt8((Int64(i) % 251) + 1)) {
                    matched = false
                    break
                }
            }
            @Assert(matched)
            uploadedRecording.store(false)
        }
        client.close()
        newServer.close()
        asanGC()
    }

    /*
     * the replayed cache ends exactly on the stream window boundary
     * (first attempt consumes exactly the server's initial window of 65535
     * bytes before the connection dies): the retry must not mistake the
     * zero window for the body end, the restarted server (which delays
     * reading so no WINDOW_UPDATE arrives during the replay) receives the
     * complete body
     */
    @TestCase
    func streamingBodyReplayedAcrossWindowBoundary(): Unit {
        let client = ClientBuilder().tlsConfig(clientConfig())
            .readTimeout(15 * Duration.second)
            .writeTimeout(8 * Duration.second)
            .build()
        client.logger.level = LogLevel.OFF
        let total: Int64 = 65535 + 1024
        // v1: handler stalls without reading the request body, the client
        // blocks on the drained stream window until the server is closed
        let stallServer = ServerBuilder().addr("127.0.0.1").port(0)
            .tlsConfig(serverConfig()).build()
        stallServer.distributor.register("/upload", { ctx =>
            sleep(Duration.second * 30)
            ctx.responseBuilder.body("late")
        })
        spawn { stallServer.serve() }
        while (stallServer.port == 0) { sleep(Duration.millisecond) }
        let port = stallServer.port

        let req = HttpRequestBuilder().put()
            .url("https://127.0.0.1:${port}/upload")
            .body(H2DeadConnPatternStream(total))
            .build()
        let fut = spawn { client.send(req) }
        sleep(Duration.second * 2)
        stallServer.close()
        try {
            let r = fut.get()
            // a response here means the attempt was not aborted as expected
            @Assert(r.status == 0)
        } catch (e: Exception) {
            // expected: the stalled attempt dies with the connection
        }

        // v2: delay reading so the replay gets no WINDOW_UPDATE, then record
        let newServer = ServerBuilder().addr("127.0.0.1").port(port)
            .tlsConfig(serverConfig()).build()
        newServer.distributor.register("/upload", { ctx =>
            sleep(Duration.second * 2)
            let body = readAllBytes(ctx.request.body)
            synchronized(uploadedLock) {
                if (uploadedRecording.load()) {
                    uploadedBody.add(all: body)
                }
            }
            ctx.responseBuilder.body("len=${body.size}")
        })
        spawn { newServer.serve() }
        while (newServer.port == 0) { sleep(Duration.millisecond) }
        synchronized(uploadedLock) {
            uploadedBody.clear()
            uploadedRecording.store(true)
        }

        let resp2 = client.send(req)
        @Assert(resp2.status == 200)
        @Assert(readAllBody(resp2.body) == "len=${total}")
        synchronized(uploadedLock) {
            @Assert(Int64(uploadedBody.size) == total)
            var matched = true
            for (i in 0..total) {
                if (uploadedBody[i] != UInt8((Int64(i) % 251) + 1)) {
                    matched = false
                    break
                }
            }
            @Assert(matched)
            uploadedRecording.store(false)
        }
        client.close()
        newServer.close()
        asanGC()
    }
}
