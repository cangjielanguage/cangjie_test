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
 *      Test that the CONNECT tunnel request forwards Proxy-Authorization:
 *      1. a caller-provided Proxy-Authorization header must be forwarded;
 *      2. credentials embedded in the proxy URL must be forwarded (regression);
 *      3. URL-embedded credentials take precedence over the caller-provided
 *         header, matching the plain-proxy path.
 * Test API:
 *      ClientBuilder.httpsProxy / Client.send
 */
package tests.client1_1

import stdx.net.http.*
import {asan.*, tlsconfig.*}
import std.net.*
import std.collection.*
import std.convert.*
import std.unittest.*
import std.unittest.testmacro.*
import std.time.*
import std.sync.*
import std.io.*
import stdx.log.*
import stdx.net.tls.*

// ASSERT: scan proxy-authorization: ****
// ASSERT: scan authorization: ****
// ASSERT: scan cookie: ****
// ASSERT: scan-not Basic dXNlcjpwYXNz

@Test
class TestClient1_1HttpsProxyAuth {
    func startTlsServer(): Server {
        var cfg = serverConfig()
        cfg.supportedAlpnProtocols = ["http/1.1"]
        let server = ServerBuilder()
                    .addr("127.0.0.1")
                    .port(0)
                    .tlsConfig(cfg)
                    .build()
        server.distributor.register("/", {httpContext =>
            httpContext.responseBuilder.body("proxy-auth-ok")
        })
        spawn {
            server.serve()
        }
        return server
    }

    // TLS server that echoes whether the origin request carried proxy-authorization
    func startAuthEchoServer(): Server {
        var cfg = serverConfig()
        cfg.supportedAlpnProtocols = ["http/1.1"]
        let server = ServerBuilder()
                    .addr("127.0.0.1")
                    .port(0)
                    .tlsConfig(cfg)
                    .build()
        server.distributor.register("/", {httpContext =>
            let hasAuth = httpContext.request.headers.get("proxy-authorization").size > 0
            httpContext.responseBuilder.body(if (hasAuth) {
                "auth-leaked"
            } else {
                "no-auth"
            })
        })
        spawn {
            server.serve()
        }
        return server
    }

    func drainHead(sock: TcpSocket): String {
        let buf = Array<UInt8>(8192, repeat: 0)
        var head = ""
        while (true) {
            let n = sock.read(buf)
            if (n <= 0) {
                break
            }
            head = head + String.fromUtf8(buf[0..n])
            if (head.contains("\r\n\r\n")) {
                break
            }
        }
        return head
    }

    // raw proxy: captures the CONNECT request head, then tunnels to the target server
    func runProxy(proxy: TcpServerSocket, sc: SyncCounter, captured: ArrayList<String>): Unit {
        try {
            proxy.bind()
            sc.dec()
            let socket = proxy.accept()
            socket.readTimeout = Duration.second * 10
            let head = drainHead(socket)
            captured.add(head)
            @Expect(head.contains("CONNECT 127.0.0.1:"), true)

            // resolve the target server from the CONNECT request-target
            let a: Array<String> = head.split(" ")
            let addrAndPort = a[1].split(":")
            let realServerAddr = addrAndPort[0]
            let realServerPort = addrAndPort[1]

            let remoteSocket = TcpSocket(realServerAddr, UInt16.parse(realServerPort))
            remoteSocket.connect()
            socket.write("HTTP/1.1 200 Connection Established\r\n\r\n".toArray())

            spawn {
                try {
                    while (true) {
                        let buf1 = Array<UInt8>(5000, repeat: 0)
                        let i1 = socket.read(buf1)
                        if (i1 <= 0) {
                            break
                        }
                        remoteSocket.write(buf1[0..i1])
                    }
                } catch (e: Exception) {
                }
            }

            try {
                while (true) {
                    let buf1 = Array<UInt8>(5000, repeat: 0)
                    let i1 = remoteSocket.read(buf1)
                    if (i1 <= 0) {
                        break
                    }
                    socket.write(buf1[0..i1])
                }
            } catch (e: Exception) {
            }
            remoteSocket.close()
            socket.close()
        } catch (e: Exception) {
            println(e.message)
        } finally {
            proxy.close()
        }
    }

    func newClient(proxyPort: UInt16): Client {
        var cfg = clientConfig()
        cfg.supportedAlpnProtocols = ["http/1.1"]
        return ClientBuilder().tlsConfig(cfg).httpsProxy("http://127.0.0.1:${proxyPort}").build()
    }

    func readAll(input: InputStream): String {
        let buf = Array<UInt8>(4096, repeat: 0)
        var out = ""
        while (true) {
            let n = input.read(buf)
            if (n <= 0) {
                break
            }
            out = out + String.fromUtf8(buf[0..n])
        }
        return out
    }

    @TestCase
    func httpsProxyForwardsProxyAuthHeader(): Unit {
        let server = startTlsServer()
        sleep(Duration.millisecond * 100)
        let serverPort = server.port

        let proxy = TcpServerSocket(bindAt: 0)
        let captured = ArrayList<String>()
        let sc = SyncCounter(1)
        spawn { runProxy(proxy, sc, captured) }
        sc.waitUntilZero()
        let proxyPort = (proxy.localAddress as IPSocketAddress)?.port ?? 0

        let client = newClient(proxyPort)
        let req = HttpRequestBuilder()
                    .url("https://127.0.0.1:${serverPort}/")
                    .header("Proxy-Authorization", "Basic dXNlcjpwYXNz")
                    .build()
        let resp = client.send(req)
        let body = readAll(resp.body)
        @Expect(resp.status, 200)
        @Expect(body, "proxy-auth-ok")
        @Expect(captured.size, 1)
        @Expect(captured[0].contains("proxy-authorization: Basic dXNlcjpwYXNz"), true)
        client.close()
        server.close()
        sleep(Duration.millisecond * 200)
        asanGC()
        println("https_proxy_forwards_proxy_auth_header_ok")
    }

    @TestCase
    func httpsProxyForwardsProxyUrlUserInfo(): Unit {
        let server = startTlsServer()
        sleep(Duration.millisecond * 100)
        let serverPort = server.port

        let proxy = TcpServerSocket(bindAt: 0)
        let captured = ArrayList<String>()
        let sc = SyncCounter(1)
        spawn { runProxy(proxy, sc, captured) }
        sc.waitUntilZero()
        let proxyPort = (proxy.localAddress as IPSocketAddress)?.port ?? 0

        var cfg = clientConfig()
        cfg.supportedAlpnProtocols = ["http/1.1"]
        let client = ClientBuilder().tlsConfig(cfg)
            .httpsProxy("http://user:password@127.0.0.1:${proxyPort}").build()
        let req = HttpRequestBuilder()
                    .url("https://127.0.0.1:${serverPort}/")
                    .build()
        let resp = client.send(req)
        let body = readAll(resp.body)
        @Expect(resp.status, 200)
        @Expect(body, "proxy-auth-ok")
        @Expect(captured.size, 1)
        @Expect(captured[0].contains("proxy-authorization: Basic dXNlcjpwYXNzd29yZA=="), true)
        client.close()
        server.close()
        sleep(Duration.millisecond * 200)
        asanGC()
        println("https_proxy_forwards_proxy_url_user_info_ok")
    }

    @TestCase
    func httpsProxyUrlUserInfoTakesPrecedence(): Unit {
        let server = startTlsServer()
        sleep(Duration.millisecond * 100)
        let serverPort = server.port

        let proxy = TcpServerSocket(bindAt: 0)
        let captured = ArrayList<String>()
        let sc = SyncCounter(1)
        spawn { runProxy(proxy, sc, captured) }
        sc.waitUntilZero()
        let proxyPort = (proxy.localAddress as IPSocketAddress)?.port ?? 0

        var cfg = clientConfig()
        cfg.supportedAlpnProtocols = ["http/1.1"]
        let client = ClientBuilder().tlsConfig(cfg)
            .httpsProxy("http://user:password@127.0.0.1:${proxyPort}").build()
        let req = HttpRequestBuilder()
                    .url("https://127.0.0.1:${serverPort}/")
                    .header("Proxy-Authorization", "Basic Zm9vOmJhcg==")
                    .build()
        let resp = client.send(req)
        let body = readAll(resp.body)
        @Expect(resp.status, 200)
        @Expect(body, "proxy-auth-ok")
        @Expect(captured.size, 1)
        @Expect(captured[0].contains("proxy-authorization: Basic dXNlcjpwYXNzd29yZA=="), true)
        @Expect(captured[0].contains("Zm9vOmJhcg=="), false)
        client.close()
        server.close()
        sleep(Duration.millisecond * 200)
        asanGC()
        println("https_proxy_url_user_info_takes_precedence_ok")
    }

    // raw proxy: accepts `count` CONNECTs and captures every head;
    // each connection is handled by a dedicated thread so that pooled
    // (keep-alive) tunnels do not block the next accept
    func runProxyMany(proxy: TcpServerSocket, sc: SyncCounter, captured: ArrayList<String>, count: Int64): Unit {
        try {
            proxy.bind()
            sc.dec()
            var i = 0
            while (i < count) {
                let socket = proxy.accept()
                spawn { handleTunnelConn(socket, captured) }
                i++
            }
        } catch (e: Exception) {
            println(e.message)
        } finally {
            proxy.close()
        }
    }

    func handleTunnelConn(socket: TcpSocket, captured: ArrayList<String>): Unit {
        try {
            socket.readTimeout = Duration.second * 10
            let head = drainHead(socket)
            captured.add(head)
            @Expect(head.contains("CONNECT 127.0.0.1:"), true)

            let a: Array<String> = head.split(" ")
            let addrAndPort = a[1].split(":")
            let remoteSocket = TcpSocket(addrAndPort[0], UInt16.parse(addrAndPort[1]))
            remoteSocket.connect()
            socket.write("HTTP/1.1 200 Connection Established\r\n\r\n".toArray())

            spawn {
                try {
                    while (true) {
                        let buf1 = Array<UInt8>(5000, repeat: 0)
                        let i1 = socket.read(buf1)
                        if (i1 <= 0) {
                            break
                        }
                        remoteSocket.write(buf1[0..i1])
                    }
                } catch (e: Exception) {
                }
            }

            while (true) {
                let buf1 = Array<UInt8>(5000, repeat: 0)
                let i1 = remoteSocket.read(buf1)
                if (i1 <= 0) {
                    break
                }
                socket.write(buf1[0..i1])
            }
            remoteSocket.close()
            socket.close()
        } catch (e: Exception) {
            println(e.message)
        }
    }

    // RFC 9110 11.7.1: proxy credentials must not be forwarded to the origin server
    @TestCase
    func httpsProxyDoesNotLeakAuthToOrigin(): Unit {
        let server = startAuthEchoServer()
        sleep(Duration.millisecond * 100)
        let serverPort = server.port

        let proxy = TcpServerSocket(bindAt: 0)
        let captured = ArrayList<String>()
        let sc = SyncCounter(1)
        spawn { runProxyMany(proxy, sc, captured, 1) }
        sc.waitUntilZero()
        let proxyPort = (proxy.localAddress as IPSocketAddress)?.port ?? 0

        let client = newClient(proxyPort)
        let req = HttpRequestBuilder()
                    .url("https://127.0.0.1:${serverPort}/")
                    .header("Proxy-Authorization", "Basic dXNlcjpwYXNz")
                    .build()
        let resp = client.send(req)
        let body = readAll(resp.body)
        @Expect(resp.status, 200)
        @Expect(body, "no-auth")
        @Expect(captured.size, 1)
        @Expect(captured[0].contains("proxy-authorization: Basic dXNlcjpwYXNz"), true)
        client.close()
        server.close()
        sleep(Duration.millisecond * 200)
        asanGC()
        println("https_proxy_does_not_leak_auth_to_origin_ok")
    }

    // requests with different credentials must not reuse each other's tunnel
    @TestCase
    func httpsProxyDistinctAuthNoTunnelReuse(): Unit {
        let server = startTlsServer()
        sleep(Duration.millisecond * 100)
        let serverPort = server.port

        let proxy = TcpServerSocket(bindAt: 0)
        let captured = ArrayList<String>()
        let sc = SyncCounter(1)
        spawn { runProxyMany(proxy, sc, captured, 2) }
        sc.waitUntilZero()
        let proxyPort = (proxy.localAddress as IPSocketAddress)?.port ?? 0

        let client = newClient(proxyPort)
        // request A with credential user:pass -> CONNECT #1 carries user:pass
        let req1 = HttpRequestBuilder()
                    .url("https://127.0.0.1:${serverPort}/")
                    .header("Proxy-Authorization", "Basic dXNlcjpwYXNz")
                    .build()
        let resp1 = client.send(req1)
        @Expect(resp1.status, 200)
        @Expect(readAll(resp1.body), "proxy-auth-ok")
        // request B with credential admin:admin -> must establish a new tunnel,
        // carrying admin:admin instead of reusing the tunnel of request A
        let req2 = HttpRequestBuilder()
                    .url("https://127.0.0.1:${serverPort}/")
                    .header("Proxy-Authorization", "Basic YWRtaW46YWRtaW4=")
                    .build()
        let resp2 = client.send(req2)
        @Expect(resp2.status, 200)
        @Expect(readAll(resp2.body), "proxy-auth-ok")
        sleep(Duration.millisecond * 200)
        @Expect(captured.size, 2)
        @Expect(captured[0].contains("Basic dXNlcjpwYXNz"), true)
        @Expect(captured[1].contains("Basic YWRtaW46YWRtaW4="), true)
        @Expect(captured[1].contains("Basic dXNlcjpwYXNz"), false)
        // request A again with the same credential -> reuses the tunnel of request A
        let req3 = HttpRequestBuilder()
                    .url("https://127.0.0.1:${serverPort}/")
                    .header("Proxy-Authorization", "Basic dXNlcjpwYXNz")
                    .build()
        let resp3 = client.send(req3)
        @Expect(resp3.status, 200)
        @Expect(readAll(resp3.body), "proxy-auth-ok")
        sleep(Duration.millisecond * 200)
        @Expect(captured.size, 2)
        client.close()
        server.close()
        sleep(Duration.millisecond * 200)
        asanGC()
        println("https_proxy_distinct_auth_no_tunnel_reuse_ok")
    }

    // the caller's request object must not be modified: sending the same
    // request object twice keeps working with the same credential and tunnel
    @TestCase
    func httpsProxyReuseSameRequestObject(): Unit {
        let server = startTlsServer()
        sleep(Duration.millisecond * 100)
        let serverPort = server.port

        let proxy = TcpServerSocket(bindAt: 0)
        let captured = ArrayList<String>()
        let sc = SyncCounter(1)
        spawn { runProxyMany(proxy, sc, captured, 1) }
        sc.waitUntilZero()
        let proxyPort = (proxy.localAddress as IPSocketAddress)?.port ?? 0

        let client = newClient(proxyPort)
        let req = HttpRequestBuilder()
                    .url("https://127.0.0.1:${serverPort}/")
                    .header("Proxy-Authorization", "Basic dXNlcjpwYXNz")
                    .build()
        let resp1 = client.send(req)
        @Expect(resp1.status, 200)
        @Expect(readAll(resp1.body), "proxy-auth-ok")
        // resend the SAME request object: the credential must still be present
        let resp2 = client.send(req)
        @Expect(resp2.status, 200)
        @Expect(readAll(resp2.body), "proxy-auth-ok")
        // same credential -> both requests share one tunnel
        @Expect(captured.size, 1)
        @Expect(captured[0].contains("proxy-authorization: Basic dXNlcjpwYXNz"), true)
        client.close()
        server.close()
        sleep(Duration.millisecond * 200)
        asanGC()
        println("https_proxy_reuse_same_request_object_ok")
    }

    // sensitive credential fields (proxy-authorization / authorization /
    // cookie) are masked in DEBUG logs; see the ASSERT entries at the top
    @TestCase
    func httpsProxyMasksCredentialsInDebugLog(): Unit {
        let server = startTlsServer()
        sleep(Duration.millisecond * 100)
        let serverPort = server.port

        let proxy = TcpServerSocket(bindAt: 0)
        let captured = ArrayList<String>()
        let sc = SyncCounter(1)
        spawn { runProxyMany(proxy, sc, captured, 1) }
        sc.waitUntilZero()
        let proxyPort = (proxy.localAddress as IPSocketAddress)?.port ?? 0

        let client = newClient(proxyPort)
        client.logger.level = LogLevel.DEBUG
        let req = HttpRequestBuilder()
                    .url("https://127.0.0.1:${serverPort}/")
                    .header("Proxy-Authorization", "Basic dXNlcjpwYXNz")
                    .header("Authorization", "Basic dXNlcjpwYXNz")
                    .header("Cookie", "k=v")
                    .build()
        let resp = client.send(req)
        @Expect(resp.status, 200)
        @Expect(readAll(resp.body), "proxy-auth-ok")
        client.close()
        server.close()
        sleep(Duration.millisecond * 200)
        asanGC()
        println("https_proxy_masks_credentials_in_debug_log_ok")
    }
}

/* SCAN-IN
https_proxy_forwards_proxy_auth_header_ok
 */
