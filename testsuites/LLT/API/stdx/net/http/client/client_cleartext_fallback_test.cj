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
 * Test description: h2c is not supported, a client with h2 in its ALPN
 * protocols must still serve cleartext http:// targets, falling back to
 * HTTP/1.1 silently instead of throwing (issue 436).
 *
 * Test API:
 *		class Client
 *		func ClientBuilder.tlsConfig(config: TlsConfig): ClientBuilder
 *		func HttpRequestBuilder.version(version: Protocol): HttpRequestBuilder
 *		prop HttpResponse.version: Protocol
 */

package tests.client

import stdx.net.http.*
import stdx.log.*
import std.time.*
import stdx.net.tls.*
import stdx.crypto.x509.X509Certificate
import std.sync.*
import std.unittest.*
import std.unittest.testmacro.*
import {asan.*, tlsconfig.*}

@Test
class TestCleartextFallback {
    var server: ?Server = None

    @TestCase
    func h2OnlyAlpnPlainTarget(): Unit {
        startServer()
        let client = ClientBuilder().tlsConfig(clientConfig()).build()
        sleep(Duration.second)
        let resp = client.get("http://127.0.0.1:${(server?.port).getOrThrow()}")
        @Assert(readBody(resp), "ok")
        @Assert(resp.version, HTTP1_1)
        client.close()
        server?.close()
    }

    @TestCase
    func h2WithH1AlpnPlainTarget(): Unit {
        startServer()
        var cfg = clientConfig()
        cfg.supportedAlpnProtocols = ["h2", "http/1.1"]
        let client = ClientBuilder().tlsConfig(cfg).build()
        sleep(Duration.second)
        let resp = client.get("http://127.0.0.1:${(server?.port).getOrThrow()}")
        @Assert(readBody(resp), "ok")
        @Assert(resp.version, HTTP1_1)
        client.close()
        server?.close()
    }

    @TestCase
    func explicitH2VersionPlainTarget(): Unit {
        startServer()
        let client = ClientBuilder().tlsConfig(clientConfig()).build()
        sleep(Duration.second)
        let req = HttpRequestBuilder().get().url("http://127.0.0.1:${(server?.port).getOrThrow()}")
            .version(HTTP2_0).build()
        let resp = client.send(req)
        @Assert(readBody(resp), "ok")
        @Assert(resp.version, HTTP1_1)
        client.close()
        server?.close()
    }

    @TestCase
    func versionEscapeHatchPlainTarget(): Unit {
        startServer()
        let client = ClientBuilder().tlsConfig(clientConfig()).build()
        sleep(Duration.second)
        let req = HttpRequestBuilder().get().url("http://127.0.0.1:${(server?.port).getOrThrow()}")
            .version(HTTP1_1).build()
        let resp = client.send(req)
        @Assert(readBody(resp), "ok")
        @Assert(resp.version, HTTP1_1)
        client.close()
        server?.close()
    }

    @TestCase
    func httpsStillNegotiatesH2(): Unit {
        startServer(cfg: serverConfig())
        let client = ClientBuilder().tlsConfig(clientConfig()).build()
        sleep(Duration.second)
        let resp = client.get("https://127.0.0.1:${(server?.port).getOrThrow()}")
        @Assert(readBody(resp), "ok")
        @Assert(resp.version, HTTP2_0)
        client.close()
        server?.close()
        asanGC()
    }

    func readBody(resp: HttpResponse): String {
        let buf = Array<UInt8>(10, repeat: 0)
        let len = resp.body.read(buf)
        return String.fromUtf8(buf[..len])
    }

    func startServer(cfg!: ?TlsServerConfig = None): Unit {
        let serverBuilder = ServerBuilder().addr("127.0.0.1").port(0)
        if (cfg.isSome()) {
            serverBuilder.tlsConfig(cfg.getOrThrow())
        }
        server = serverBuilder.build()
        server?.distributor.register("/", {
            ctx => ctx.responseBuilder.body("ok")
        })

        spawn {
            server?.serve()
        }
    }
}
