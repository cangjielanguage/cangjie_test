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
 * Compatibility regression for the client-side default maxHeaderListSize.
 * SETTINGS_MAX_HEADER_LIST_SIZE bounds the DECODED header list size
 * (RFC 9113 section 6.5.2). The client default stays UInt32.Max, so responses
 * with header lists larger than 8192 bytes (large Set-Cookie chains, token
 * headers ...) keep working without any application change. The MC-6 memory
 * bounding for response field blocks is provided by the wire-level cap
 * (MAX_HEADER_BLOCK_WIRE_CAP) and the declared-length-vs-remaining check in
 * the HPACK decoder, which are independent of this default.
 *
 * Scenario: the server responds with a single 9000-byte header value (> 8192).
 * A client built with default settings must receive the response normally and
 * the connection must stay usable for a follow-up request.
 */

package tests.client2_0

import stdx.net.http.*
import std.io.*
import std.sync.*
import std.time.*
import std.unittest.*
import std.unittest.testmacro.*
import {asan.*, tlsconfig.*}

const BIG_HEADER_SIZE: Int64 = 9000 // > 8192 default-bounded decoded size

@Test
class TestBigResponseHeadersDefaultClient {
    let server = ServerBuilder().addr("127.0.0.1").port(0).tlsConfig(serverConfig()).build()

    @TestCase
    func testDefaultClientAcceptsLargeResponseHeader(): Unit {
        startServer()
        // default ClientBuilder: maxHeaderListSize stays UInt32.Max
        let client = ClientBuilder().tlsConfig(clientConfig()).build()
        sleep(Duration.second)

        let req = HttpRequestBuilder()
            .version(HTTP2_0)
            .url("https://127.0.0.1:${server.port}/bh")
            .readTimeout(Duration.second * 5)
            .build()
        let resp = client.send(req)
        @Expect(resp.status, 200)
        let big = resp.headers.getFirst("x-big") ?? ""
        @Expect(Int64(big.size), BIG_HEADER_SIZE)

        // the connection must survive: a follow-up request on the same
        // connection works
        let req2 = HttpRequestBuilder()
            .version(HTTP2_0)
            .url("https://127.0.0.1:${server.port}/ok")
            .readTimeout(Duration.second * 5)
            .build()
        let resp2 = client.send(req2)
        @Expect(resp2.status, 200)

        client.close()
        server.close()
        asanGC()
    }

    func startServer(): Unit {
        server.distributor.register("/bh", { ctx =>
            ctx.responseBuilder.header("x-big", bigValue()).body("ok")
        })
        server.distributor.register("/ok", { ctx =>
            ctx.responseBuilder.body("ok")
        })
        spawn {
            server.serve()
        }
        while (server.port == 0) {
            sleep(Duration.millisecond * 10)
        }
    }
}

func bigValue(): String {
    String.fromUtf8(Array<Byte>(BIG_HEADER_SIZE, repeat: b'v'))
}
