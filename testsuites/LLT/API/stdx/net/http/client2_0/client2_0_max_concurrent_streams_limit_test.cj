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
// RUN-EXEC-PIPE-0: %set_stdx_path %run %run_opt %output %run_utest_opt %run_args 2>&1 | compare %f

/*
 * Test description:
 *      1. when maxConcurrentStreams on server side is set to 0, the first client request must be
 *         rejected locally with a clear HttpException, instead of being sent to the peer and reset
 *         with an opaque "Stream closed." (issue #1112)
 *      2. when maxConcurrentStreams on server side is set to 1 and two requests are sent
 *         concurrently while the handler blocks, the second request must also be rejected locally
 *         with a clear HttpException
 * Test API:
 *      public class ServerBuilder {
 *          public func maxConcurrentStreams(size: UInt32): ServerBuilder
 *      }
 *      public func send(request: HttpRequest): HttpResponse
 */
package tests.client2_0

import stdx.net.http.*
import std.time.*
import stdx.log.*
import std.sync.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*
import stdx.net.tls.*
import stdx.crypto.x509.X509Certificate
import {asan.*, tlsconfig.*}

@Test
class TestClientMaxConcurrentStreamsLimit {
    @TestCase
    func clientMaxConcurrentStreamsZero(): Unit {
        let server = ServerBuilder().addr("127.0.0.1").port(0).tlsConfig(serverConfig())
            .maxConcurrentStreams(0).build()
        @Assert(server.maxConcurrentStreams, 0)
        server.logger.level = LogLevel.OFF
        server.distributor.register("clientMaxConcurrentStreamsZero", {_ => sleep(Duration.hour)})
        spawn { server.serve() }
        sleep(Duration.millisecond * 100)

        let client = ClientBuilder().tlsConfig(clientConfig()).readTimeout(Duration.second).build()
        client.logger.level = LogLevel.OFF
        let request = HttpRequestBuilder().version(HTTP2_0)
            .url("https://127.0.0.1:${server.port}/clientMaxConcurrentStreamsZero").build()
        try {
            let _ = client.send(request)
            println("request unexpectedly succeeded")
        } catch (e: Exception) {
            println("${e}")
        }
        client.close()
        server.close()
        asanGC()
    }

    @TestCase
    func clientMaxConcurrentStreamsExceedsLimit(): Unit {
        let server = ServerBuilder().addr("127.0.0.1").port(0).tlsConfig(serverConfig())
            .maxConcurrentStreams(1).build()
        @Assert(server.maxConcurrentStreams, 1)
        server.logger.level = LogLevel.OFF
        server.distributor.register("clientMaxConcurrentStreamsExceedsLimit", {_ => sleep(Duration.hour)})
        spawn { server.serve() }
        sleep(Duration.millisecond * 100)

        let client = ClientBuilder().tlsConfig(clientConfig()).readTimeout(Duration.second).build()
        client.logger.level = LogLevel.OFF
        let request = HttpRequestBuilder().version(HTTP2_0)
            .url("https://127.0.0.1:${server.port}/clientMaxConcurrentStreamsExceedsLimit").build()
        let fList = ArrayList<Future<Unit>>()
        for (_ in 0..2) {
            let f = spawn {
                try {
                    let _ = client.send(request)
                } catch (e: Exception) {
                    println("${e}")
                }
            }
            fList.add(f)
        }
        for (f in fList) {
            f.get()
        }
        client.close()
        server.close()
        asanGC()
    }
}

//ASSERT:scan HttpException: Active streams count '0' reaches limit.
//ASSERT:scan HttpException: Active streams count '1' reaches limit.
