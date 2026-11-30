/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// EXEC: %compiler %import-cangjie-stdx  %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC-PIPE-0: %set_stdx_path %run %run_opt %output %run_utest_opt %run_args 2>&1

/*
 * Test description: httpsProxy CONNECT tunnel error responses (502/407)
 * must be observable: HttpException with status code, reason phrase and
 * the Proxy-Authenticate challenge, never an empty-message exception.
 *
 * Test API: ClientBuilder.httpsProxy, Client.get, Client.send
 *
 * Issue: cangjie_stdx#452
 */

package tests.client

import stdx.net.http.*
import stdx.net.tls.*
import stdx.net.tls.common.*
import std.net.*
import std.io.*
import std.sync.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

func readConnectRequest(sock: TcpSocket): String {
    sock.readTimeout = Duration.second * 10
    let acc = ArrayList<UInt8>()
    let tmp = Array<UInt8>(4096, repeat: 0)
    while (true) {
        let n = sock.read(tmp)
        if (n <= 0) {
            break
        }
        for (i in 0..n) {
            acc.add(tmp[i])
        }
        if (String.fromUtf8(acc.toArray()).contains("\r\n\r\n")) {
            break
        }
    }
    return String.fromUtf8(acc.toArray())
}

// scripted CONNECT proxy: reads the CONNECT request, replies with the
// given status line and extra headers, then closes the connection.
// returns the listening port after the socket is bound (sc decremented).
func startScriptedProxy(statusLine: String, extraHeaders: Array<(String, String)>, sc: SyncCounter): UInt16 {
    let listener = TcpServerSocket(bindAt: 0)
    listener.bind()
    let port = (listener.localAddress as IPSocketAddress)?.port ?? 0
    sc.dec()
    spawn {
        try {
            let sock = listener.accept()
            let _ = readConnectRequest(sock)
            let head = StringBuilder()
            head.append(statusLine)
            head.append("\r\n")
            for ((k, v) in extraHeaders) {
                head.append("${k}: ${v}\r\n")
            }
            head.append("Content-Length: 0\r\n\r\n")
            sock.write(head.toString().toArray())
            sock.close()
        } catch (e: Exception) {
        }
        listener.close()
    }
    return port
}

func buildTunnelClient(proxyPort: UInt16, alpnH2!: Bool = false): Client {
    var cfg = TlsClientConfig()
    cfg.verifyMode = TrustAll
    if (alpnH2) {
        cfg.supportedAlpnProtocols = ["h2"]
    }
    return ClientBuilder().httpsProxy("http://127.0.0.1:${proxyPort}")
        .tlsConfig(cfg).readTimeout(6 * Duration.second).build()
}

@Test
class TestConnectProxyError {
    // CONNECT answered 502: error must carry status code and reason phrase
    @TestCase
    func connect502Observable(): Unit {
        let sc = SyncCounter(1)
        let pp = startScriptedProxy("HTTP/1.1 502 Bad Gateway", Array<(String, String)>(), sc)
        sc.waitUntilZero()
        let c = buildTunnelClient(pp)
        var msg = ""
        var isHttpExc = false
        try {
            let resp = c.get("https://127.0.0.1:19499/")
            msg = "unexpected status=${resp.status}"
        } catch (e: HttpException) {
            isHttpExc = true
            msg = e.message
        } catch (e: Exception) {
            msg = "unexpected exception: ${e.message}"
        }
        @Expect(isHttpExc, true)
        @Expect(msg.isEmpty(), false)
        @Expect(msg.contains("proxy CONNECT failed"), true)
        @Expect(msg.contains("502"), true)
        @Expect(msg.contains("Bad Gateway"), true)
        c.close()
    }

    // CONNECT answered 407: the Proxy-Authenticate challenge must be
    // observable so callers can build credentials and retry (RFC 7235)
    @TestCase
    func connect407Observable(): Unit {
        let sc = SyncCounter(1)
        let pp = startScriptedProxy("HTTP/1.1 407 Proxy Authentication Required",
            [("Proxy-Authenticate", "Basic realm=\"mitm\"")], sc)
        sc.waitUntilZero()
        let c = buildTunnelClient(pp)
        var msg = ""
        var isHttpExc = false
        try {
            let resp = c.get("https://127.0.0.1:19499/")
            msg = "unexpected status=${resp.status}"
        } catch (e: HttpException) {
            isHttpExc = true
            msg = e.message
        } catch (e: Exception) {
            msg = "unexpected exception: ${e.message}"
        }
        @Expect(isHttpExc, true)
        @Expect(msg.isEmpty(), false)
        @Expect(msg.contains("proxy CONNECT failed"), true)
        @Expect(msg.contains("407"), true)
        @Expect(msg.contains("Proxy Authentication Required"), true)
        @Expect(msg.contains("proxy-authenticate: Basic realm=\"mitm\""), true)
        c.close()
    }

    // CONNECT answered 407 with multiple challenges (RFC 7235 allows
    // several Proxy-Authenticate fields): none of them may be lost
    @TestCase
    func connect407MultiChallengeObservable(): Unit {
        let sc = SyncCounter(1)
        let pp = startScriptedProxy("HTTP/1.1 407 Proxy Authentication Required",
            [("Proxy-Authenticate", "Negotiate"), ("Proxy-Authenticate", "Basic realm=\"mitm\"")], sc)
        sc.waitUntilZero()
        let c = buildTunnelClient(pp)
        var msg = ""
        var isHttpExc = false
        try {
            let resp = c.get("https://127.0.0.1:19499/")
            msg = "unexpected status=${resp.status}"
        } catch (e: HttpException) {
            isHttpExc = true
            msg = e.message
        } catch (e: Exception) {
            msg = "unexpected exception: ${e.message}"
        }
        @Expect(isHttpExc, true)
        @Expect(msg.isEmpty(), false)
        @Expect(msg.contains("407"), true)
        @Expect(msg.contains("proxy-authenticate: Negotiate, Basic realm=\"mitm\""), true)
        c.close()
    }

    // H2 engine tunnel path: same observability for CONNECT failure
    @TestCase
    func connect502ObservableH2(): Unit {
        let sc = SyncCounter(1)
        let pp = startScriptedProxy("HTTP/1.1 502 Bad Gateway", Array<(String, String)>(), sc)
        sc.waitUntilZero()
        let c = buildTunnelClient(pp, alpnH2: true)
        var msg = ""
        var isHttpExc = false
        try {
            let req = HttpRequestBuilder().url("https://127.0.0.1:19499/").version(HTTP2_0).build()
            let resp = c.send(req)
            msg = "unexpected status=${resp.status}"
        } catch (e: HttpException) {
            isHttpExc = true
            msg = e.message
        } catch (e: Exception) {
            msg = "unexpected exception: ${e.message}"
        }
        @Expect(isHttpExc, true)
        @Expect(msg.isEmpty(), false)
        @Expect(msg.contains("proxy CONNECT failed"), true)
        @Expect(msg.contains("502"), true)
        @Expect(msg.contains("Bad Gateway"), true)
        c.close()
    }
}
