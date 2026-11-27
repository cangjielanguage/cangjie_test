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
 *      Test that the HTTP/2 CONNECT tunnel aligns with the HTTP/1.1 behavior:
 *      1. a caller-provided Proxy-Authorization header must be forwarded to
 *         the proxy on the CONNECT request and never forwarded to the origin
 *         server inside the tunnel;
 *      2. credentials embedded in the proxy URL must be forwarded (regression).
 * Test API:
 *      ClientBuilder.httpsProxy / Client.send (HTTP2_0)
 */
package tests.client2_0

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
import stdx.net.tls.*

@Test
class TestClient2_0HttpsProxyAuth {
    // TLS server (alpn h2) that echoes whether the origin request carried
    // proxy-authorization
    func startAuthEchoServer(): Server {
        var cfg = serverConfig()
        cfg.supportedAlpnProtocols = ["h2"]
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

    // raw proxy: accepts one CONNECT, captures its head, then tunnels to the
    // target server; each connection is handled by a dedicated thread
    func runProxy(proxy: TcpServerSocket, sc: SyncCounter, captured: ArrayList<String>, count: Int64): Unit {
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

    // RFC 9110 11.7.1: a caller-provided Proxy-Authorization header must be
    // forwarded to the proxy on the CONNECT request, and must never reach the
    // origin server inside the tunnel
    @TestCase
    func h2ProxyForwardsProxyAuthHeader(): Unit {
        let server = startAuthEchoServer()
        sleep(Duration.millisecond * 100)
        let serverPort = server.port

        let proxy = TcpServerSocket(bindAt: 0)
        let captured = ArrayList<String>()
        let sc = SyncCounter(1)
        spawn { runProxy(proxy, sc, captured, 1) }
        sc.waitUntilZero()
        let proxyPort = (proxy.localAddress as IPSocketAddress)?.port ?? 0

        var cfg = clientConfig()
        cfg.supportedAlpnProtocols = ["h2"]
        let client = ClientBuilder().tlsConfig(cfg).httpsProxy("http://127.0.0.1:${proxyPort}").build()
        let req = HttpRequestBuilder()
                    .version(HTTP2_0)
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
        println("h2_proxy_forwards_proxy_auth_header_ok")
    }

    @TestCase
    func h2ProxyUrlUserInfoForwardsAuth(): Unit {
        let server = startAuthEchoServer()
        sleep(Duration.millisecond * 100)
        let serverPort = server.port

        let proxy = TcpServerSocket(bindAt: 0)
        let captured = ArrayList<String>()
        let sc = SyncCounter(1)
        spawn { runProxy(proxy, sc, captured, 1) }
        sc.waitUntilZero()
        let proxyPort = (proxy.localAddress as IPSocketAddress)?.port ?? 0

        var cfg = clientConfig()
        cfg.supportedAlpnProtocols = ["h2"]
        let client = ClientBuilder().tlsConfig(cfg)
            .httpsProxy("http://user:password@127.0.0.1:${proxyPort}").build()
        let req = HttpRequestBuilder()
                    .version(HTTP2_0)
                    .url("https://127.0.0.1:${serverPort}/")
                    .build()
        let resp = client.send(req)
        let body = readAll(resp.body)
        @Expect(resp.status, 200)
        @Expect(body, "no-auth")
        @Expect(captured.size, 1)
        @Expect(captured[0].contains("proxy-authorization: Basic dXNlcjpwYXNzd29yZA=="), true)
        client.close()
        server.close()
        sleep(Duration.millisecond * 200)
        asanGC()
        println("h2_proxy_url_user_info_forwards_auth_ok")
    }
}

/* SCAN-IN
h2_proxy_forwards_proxy_auth_header_ok
 */
