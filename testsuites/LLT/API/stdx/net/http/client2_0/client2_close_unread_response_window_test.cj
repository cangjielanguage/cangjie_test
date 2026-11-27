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
// EXEC: %compiler %import-cangjie-stdx %cmp_opt %compile_lib_opt asan/asanGC.cj -o asan.%middle
// EXEC: %compiler %import-cangjie-stdx %cmp_opt %compile_lib_opt config/tlsconfig.cj -o tlsconfig.%middle
// EXEC: %compiler %import-cangjie-stdx %cmp_opt %f asan.%middle tlsconfig.%middle -o %output %cmp_utest_opt
// RUN-EXEC-PIPE-0: %set_stdx_path %run %run_opt %output %run_utest_opt %run_args 2>&1

/*
 * Test description:
 * Compatibility regression for connection-level flow control accounting.
 * The connection window is only re-credited when DATA is consumed (user read)
 * or dropped; when the user closes an unread response, the buffered frames must
 * be drained and the connection window re-credited (ClientStream.close ->
 * creditUnconsumedData), and the RST_STREAM must actually be delivered.
 * Previously HttpResponse.close() only closed the input queue, leaving the
 * connection window permanently exhausted: any later request multiplexed on the
 * same connection waited for a WINDOW_UPDATE that never came and timed out.
 *
 * Scenario: response /big carries 70000 bytes (> 65535 initial connection
 * window). The client reads only the response headers, never the body, and
 * closes the response. A subsequent request /small on the same connection must
 * complete normally.
 */

package tests.client2_0

import stdx.net.http.*
import stdx.log.*
import std.io.*
import std.sync.*
import std.time.*
import std.unittest.*
import std.unittest.testmacro.*
import {asan.*, tlsconfig.*}

const BIG_BODY_SIZE: Int64 = 70000 // exceeds the 65535 initial connection window
const SMALL_BODY_SIZE: Int64 = 1000

@Test
class TestCloseUnreadResponseWindow {
    let server = ServerBuilder().addr("127.0.0.1").port(0).tlsConfig(serverConfig()).build()

    @TestCase
    func testCloseUnreadResponseThenReuseConnection(): Unit {
        startServer()
        let client = ClientBuilder().tlsConfig(clientConfig()).build()
        sleep(Duration.second)

        // request 1: receive headers only, never read the 70000-byte body,
        // then close the response
        let req1 = HttpRequestBuilder()
            .version(HTTP2_0)
            .url("https://127.0.0.1:${server.port}/big")
            .build()
        let resp1 = client.send(req1)
        @Expect(resp1.status, 200)
        sleep(Duration.millisecond * 800) // let the server fill the connection window
        resp1.close()
        sleep(Duration.millisecond * 300) // let the re-credit and RST flush before reusing the connection

        // request 2 on the same (pooled) connection must complete: the closed
        // unread response must have re-credited the connection window
        let req2 = HttpRequestBuilder()
            .version(HTTP2_0)
            .url("https://127.0.0.1:${server.port}/small")
            .readTimeout(Duration.second * 5)
            .build()
        let resp2 = client.send(req2)
        @Expect(resp2.status, 200)
        var received: Int64 = 0
        let buf = Array<Byte>(1024, repeat: 0)
        while (true) {
            let n = resp2.body.read(buf)
            if (n <= 0) {
                break
            }
            received += n
        }
        @Expect(received, SMALL_BODY_SIZE)

        client.close()
        server.close()
        asanGC()
    }

    func startServer(): Unit {
        server.logger.level = LogLevel.DEBUG // TEMP diagnostic
        server.distributor.register("/big", { ctx =>
            ctx.responseBuilder.body(FixedBody(BIG_BODY_SIZE))
        })
        server.distributor.register("/small", { ctx =>
            ctx.responseBuilder.body(FixedBody(SMALL_BODY_SIZE))
        })
        spawn {
            server.serve()
        }
        while (server.port == 0) {
            sleep(Duration.millisecond * 10)
        }
    }
}

// body stream that always reads exactly min(totalSize, buffer.size) bytes,
// so the response totals exactly the requested size
class FixedBody <: InputStream {
    var totalSize: Int64

    public init(size: Int64) {
        totalSize = size
    }

    public func read(buffer: Array<Byte>): Int64 {
        if (totalSize <= 0) {
            return -1
        }
        let len = if (totalSize < buffer.size) { totalSize } else { buffer.size }
        for (i in 0..len) {
            buffer[i] = b'f'
        }
        totalSize -= len
        return len
    }
}
