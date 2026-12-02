/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 2
// DEPENDENCE: ../../okhttp_support
// DEPENDENCE: ../data
// EXEC: %compiler %import-cangjie-stdx %cmp_opt %link_openssl okhttp_support/common.cj %f -o %output %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt --parallel=false

/*
 * Proxy auth behavior cases (companions of the issue-1108 proxy-auth fix) and cross-scheme
 * proxy behavior cases for Cangjie/cangjie_runtime#1111.
 *
 * Proxies are scheme-scoped: httpProxy serves "http" targets and httpsProxy serves "https"
 * targets (including HTTP/2 over TLS), following the "http_proxy"/"https_proxy" environment
 * variable convention. When the proxy for the target scheme is absent, targets connect
 * directly; a proxy configured for the other scheme is ignored and a one-shot WARN is emitted
 * so the bypass is visible. crossSchemeProxyMustBeHonored below asserts this fixed semantics
 * (direct connect + WARN); the original proposal expected a cross-scheme fallback (option a)
 * and its assertion was rejected in favor of the documented option b behavior.
 */

import stdx.net.http.*
import stdx.net.tls.*
import stdx.net.tls.common.*
import stdx.crypto.x509.*
import stdx.crypto.keys.*
import std.net.*
import std.io.*
import std.convert.*
import std.fs.*
import std.collection.*
import std.time.*
import std.sync.*
import std.unittest.*
import std.unittest.testmacro.*
import stdx.log.*
import std.process.*

var hpaCaptured = ArrayList<String>()
var hpaMode407 = false

func hpaDrainHead(sock: TcpSocket): String {
    let buf = Array<UInt8>(8192, repeat: 0)
    var head = ""
    while (true) {
        let n = sock.read(buf)
        if (n <= 0) { break }
        head = head + String.fromUtf8(buf[0..n])
        if (head.contains("\r\n\r\n")) { break }
    }
    return head
}

func hpaPortOf(listener: TcpServerSocket): Int64 {
    var port: Int64 = 0
    while (port == 0) {
        sleep(Duration.millisecond)
        let t = listener.localAddress.toString()
        match (t.lastIndexOf(":")) {
            case Some(i) => port = Int64.parse(t[i + 1..])
            case None => ()
        }
    }
    return port
}

func hpaStartProxy(): (TcpServerSocket, Int64) {
    let listener = TcpServerSocket(bindAt: 0)
    listener.bind()
    spawn {
        while (true) {
            try {
                let sock = listener.accept()
                spawn {
                    let head = hpaDrainHead(sock)
                    hpaCaptured.add(head)
                    if (hpaMode407) {
                        sock.write("HTTP/1.1 407 Proxy Authentication Required\r\nProxy-Authenticate: Basic realm=\"hlt\"\r\nContent-Length: 0\r\n\r\n".toArray())
                        sock.close()
                        return
                    }
                    if (head.startsWith("CONNECT")) {
                        var tport: UInt16 = 0
                        let firstLine = head[0..(head.indexOf("\r\n") ?? head.size)]
                        let parts = firstLine.split(" ")
                        if (parts.size >= 2) {
                            let hp = parts[1]
                            match (hp.lastIndexOf(":")) {
                                case Some(i) =>
                                    try { tport = UInt16.parse(hp[i + 1..]) } catch (e: Exception) { () }
                                case None => ()
                            }
                        }
                        sock.write("HTTP/1.1 200 Connection established\r\n\r\n".toArray())
                        if (tport != 0) {
                            let up = TcpSocket("127.0.0.1", tport)
                            up.connect()
                            spawn {
                                let b1 = Array<UInt8>(8192, repeat: 0)
                                while (true) {
                                    let n = up.read(b1)
                                    if (n <= 0) { break }
                                    sock.write(b1[0..n])
                                }
                                sock.close()
                            }
                            let b2 = Array<UInt8>(8192, repeat: 0)
                            while (true) {
                                let n = sock.read(b2)
                                if (n <= 0) { break }
                                up.write(b2[0..n])
                            }
                            up.close()
                        } else {
                            sock.close()
                        }
                    } else {
                        sock.write("HTTP/1.1 200 OK\r\nContent-Length: 2\r\n\r\nok".toArray())
                        sock.close()
                    }
                }
            } catch (e: Exception) { return }
        }
    }
    let port = hpaPortOf(listener)
    return (listener, port)
}

func hpaStartSrv(tls: Bool, alpn!: Array<String> = ["http/1.1"]): Server {
    var builder = ServerBuilder().addr("127.0.0.1").port(0)
    if (tls) {
        let pem = String.fromUtf8(readToEnd(File("data/end_rsa.cer", Read)))
        let key = String.fromUtf8(readToEnd(File("data/end_rsa_private_key.pem", Read)))
        var cfg = TlsServerConfig(X509Certificate.decodeFromPem(pem), GeneralPrivateKey.decodeFromPem(key))
        cfg.supportedAlpnProtocols = alpn
        builder = builder.tlsConfig(cfg)
    }
    let s = builder.build()
    s.distributor.register("/", { ctx => ctx.responseBuilder.body("target-ok") })
    spawn { s.serve() }
    while (s.port == 0) { sleep(Duration.millisecond) }
    return s
}

func hpaHasAuth(head: String): Bool {
    return head.toAsciiLower().contains("proxy-authorization")
}


// captures WARN-level log messages so tests can assert the cross-scheme proxy warning
class WarnCapturingLogger <: Logger {
    private let lock: Mutex = Mutex()
    let warns: ArrayList<String> = ArrayList<String>()
    public var minLevel: LogLevel = LogLevel.WARN

    public mut prop level: LogLevel {
        get() {
            minLevel
        }
        set(v) {
            minLevel = v
        }
    }

    public func withAttrs(attrs: Array<Attr>): Logger {
        return this
    }

    public func log(record: LogRecord): Unit {
        if (record.level == LogLevel.WARN) {
            lock.lock()
            warns.add(record.message)
            lock.unlock()
        }
    }

    public func isClosed(): Bool {
        return false
    }

    public func close(): Unit {
        ()
    }
}

// a proxy address that is never reachable, so any request that (wrongly) honors it must fail
const UNREACHABLE_PROXY = "http://127.0.0.1:1"

// accepts and immediately closes every connection, so a request that honors this proxy fails
// fast regardless of whether the host refuses or silently drops packets to closed ports
func startClosingProxy(): TcpServerSocket {
    let s = TcpServerSocket(bindAt: 0)
    s.reuseAddress = true
    s.bind()
    spawn {
        while (true) {
            try {
                let conn = s.accept()
                conn.close()
            } catch (e: Exception) {
                break
            }
        }
    }
    return s
}

func startPlainTarget(): Server {
    let server = ServerBuilder().addr("127.0.0.1").port(0).build()
    server.distributor.register("/", { ctx => ctx.responseBuilder.body("plain-target") })
    spawn {
        server.serve()
    }
    while (server.port == 0) {
        sleep(Duration.millisecond)
    }
    return server
}

@Test
class HuntProxyAuth {
    @TestCase
    func plainProxyForwardsProxyAuth(): Unit {
        hpaCaptured.clear()
        hpaMode407 = false
        let (proxy, pport) = hpaStartProxy()
        let target = hpaStartSrv(false)
        let c = ClientBuilder().httpProxy("http://127.0.0.1:${pport}")
            .readTimeout(5 * Duration.second).build()
        let req = HttpRequestBuilder().url("http://127.0.0.1:${target.port}/")
            .header("Proxy-Authorization", "Basic dXNlcjpwYXNz").build()
        let resp = c.send(req)
        @Expect(resp.status, 200)
        @Expect(hpaCaptured.size >= 1, true)
        @Expect(hpaHasAuth(hpaCaptured[0]), true)
        c.close(); target.close(); proxy.close()
    }

    @TestCase
    func connectTunnelForwardsProxyAuth(): Unit {
        hpaCaptured.clear()
        hpaMode407 = false
        let (proxy, pport) = hpaStartProxy()
        let target = hpaStartSrv(true)
        var cCfg = TlsClientConfig()
        cCfg.verifyMode = CustomCA(X509Certificate.decodeFromPem(
            String.fromUtf8(readToEnd(File("data/root_rsa.cer", Read)))).map({c => c}))
        let c = ClientBuilder().httpsProxy("http://127.0.0.1:${pport}")
            .tlsConfig(cCfg).readTimeout(5 * Duration.second).build()
        let req = HttpRequestBuilder().url("https://127.0.0.1:${target.port}/")
            .header("Proxy-Authorization", "Basic dXNlcjpwYXNz").build()
        let resp = c.send(req)
        @Expect(resp.status, 200)
        @Expect(hpaCaptured.size >= 1, true)
        @Expect(hpaHasAuth(hpaCaptured[0]), true)
        c.close(); target.close(); proxy.close()
    }

    @TestCase
    func proxy407PassedThroughToCaller(): Unit {
        hpaCaptured.clear()
        hpaMode407 = true
        let (proxy, pport) = hpaStartProxy()
        let target = hpaStartSrv(false)
        let c = ClientBuilder().httpProxy("http://127.0.0.1:${pport}")
            .readTimeout(5 * Duration.second).build()
        let req = HttpRequestBuilder().url("http://127.0.0.1:${target.port}/")
            .header("Proxy-Authorization", "Basic dXNlcjpwYXNz").build()
        let resp = c.send(req)
        @Expect(resp.status, 407)
        @Expect(hpaCaptured.size == 1, true)
        c.close(); target.close(); proxy.close()
    }

    @TestCase
    func httpsProxySchemeMustBeHttp(): Unit {
        let e = @AssertThrows[IllegalArgumentException](ClientBuilder().httpsProxy("https://127.0.0.1:18888").build())
        @Expect(e.message.contains("http"), true)
    }

    @TestCase
    func crossSchemeProxyMustBeHonored(): Unit {
        // fixed semantics (option b): only httpProxy is configured, the https target connects
        // directly, and a single WARN makes the bypass visible; a second request does not repeat it
        let target = hpaStartSrv(true)
        let cap = WarnCapturingLogger()
        var cCfg = TlsClientConfig()
        cCfg.verifyMode = CustomCA(X509Certificate.decodeFromPem(
            String.fromUtf8(readToEnd(File("data/root_rsa.cer", Read)))).map({c => c}))
        let c = ClientBuilder().httpProxy(UNREACHABLE_PROXY)
            .tlsConfig(cCfg).logger(cap).readTimeout(3 * Duration.second).build()
        var direct = false
        try {
            let resp = c.get("https://127.0.0.1:${target.port}/")
            direct = resp.status == 200 && bodyAsString(resp.body) == "target-ok"
            @Expect(direct, true)
        } catch (e: Exception) {
            @Fail("cross-scheme bypass should connect directly under the fixed semantics: ${e}")
        }
        @Expect(cap.warns.size, 1)
        @Expect(cap.warns[0].contains("httpProxy"), true)
        @Expect(cap.warns[0].contains("does not apply to https targets"), true)
        let resp2 = c.get("https://127.0.0.1:${target.port}/")
        @Expect(resp2.status, 200)
        @Expect(cap.warns.size, 1)
        c.close(); target.close()
    }

    // credentials embedded in the proxy URL must be stripped from the warning (M-9)
    @TestCase
    func crossSchemeProxyWarnSanitized(): Unit {
        let target = hpaStartSrv(true)
        let cap = WarnCapturingLogger()
        var cCfg = TlsClientConfig()
        cCfg.verifyMode = CustomCA(X509Certificate.decodeFromPem(
            String.fromUtf8(readToEnd(File("data/root_rsa.cer", Read)))).map({c => c}))
        let c = ClientBuilder().httpProxy("http://user:secret@127.0.0.1:1")
            .tlsConfig(cCfg).logger(cap).readTimeout(3 * Duration.second).build()
        let resp = c.get("https://127.0.0.1:${target.port}/")
        @Expect(resp.status, 200)
        @Expect(cap.warns.size, 1)
        @Expect(cap.warns[0].contains("http://127.0.0.1:1"), true)
        @Expect(cap.warns[0].contains("user:secret"), false)
        c.close(); target.close()
    }

    // positive control: a proxy configured for the matching scheme is honored (the request fails
    // against the closing proxy) and must not emit the cross-scheme warning
    @TestCase
    func honoredProxyNotWarned(): Unit {
        let closingProxy = startClosingProxy()
        let target = startPlainTarget()
        let cap = WarnCapturingLogger()
        let c = ClientBuilder()
            .httpProxy("http://127.0.0.1:${(closingProxy.localAddress as IPSocketAddress).getOrThrow().port}")
            .logger(cap).readTimeout(3 * Duration.second).build()
        var honored = false
        try {
            let resp = c.get("http://127.0.0.1:${target.port}/")
            @Fail("expected the unreachable proxy to fail the request, got ${resp.status}")
        } catch (e: Exception) {
            honored = true
        }
        @Expect(honored, true)
        @Expect(cap.warns.size, 0)
        c.close(); target.close(); closingProxy.close()
    }

    // the internal CONNECT tunnel request targets the proxy address itself (url scheme "http"),
    // it must not be mistaken for an http target bypass and must not consume the one-shot flag
    @TestCase
    func httpsProxyOnlyTunnelNotWarned(): Unit {
        let closingProxy = startClosingProxy()
        let tlsServer = hpaStartSrv(true)
        let plainServer = startPlainTarget()
        let cap = WarnCapturingLogger()
        var cCfg = TlsClientConfig()
        cCfg.verifyMode = CustomCA(X509Certificate.decodeFromPem(
            String.fromUtf8(readToEnd(File("data/root_rsa.cer", Read)))).map({c => c}))
        let c = ClientBuilder()
            .httpsProxy("http://127.0.0.1:${(closingProxy.localAddress as IPSocketAddress).getOrThrow().port}")
            .tlsConfig(cCfg).logger(cap).readTimeout(3 * Duration.second).build()
        var tunnelFailed = false
        try {
            let resp = c.get("https://127.0.0.1:${tlsServer.port}/")
            @Fail("expected the closing proxy to fail the CONNECT tunnel, got ${resp.status}")
        } catch (e: Exception) {
            tunnelFailed = true
        }
        @Expect(tunnelFailed, true)
        @Expect(cap.warns.size, 0)
        let resp2 = c.get("http://127.0.0.1:${plainServer.port}/")
        @Expect(resp2.status, 200)
        @Expect(cap.warns.size, 1)
        @Expect(cap.warns[0].contains("does not apply to http targets"), true)
        c.close(); tlsServer.close(); plainServer.close(); closingProxy.close()
    }

    // a host excluded via the NO_PROXY environment variable connects directly on purpose;
    // this is an intended bypass and must not emit the cross-scheme warning
    @TestCase
    func noProxyExcludedHostNotWarned(): Unit {
        Process.current.setEnv("NO_PROXY", "127.0.0.1")
        let target = hpaStartSrv(true)
        let cap = WarnCapturingLogger()
        var cCfg = TlsClientConfig()
        cCfg.verifyMode = CustomCA(X509Certificate.decodeFromPem(
            String.fromUtf8(readToEnd(File("data/root_rsa.cer", Read)))).map({c => c}))
        let c = ClientBuilder().httpProxy(UNREACHABLE_PROXY)
            .tlsConfig(cCfg).logger(cap).readTimeout(3 * Duration.second).build()
        let resp = c.get("https://127.0.0.1:${target.port}/")
        @Expect(resp.status, 200)
        @Expect(bodyAsString(resp.body), "target-ok")
        @Expect(cap.warns.size, 0)
        c.close(); target.close()
        Process.current.removeEnv("NO_PROXY")
    }

    // the HTTP/2 client path has the same bypass behavior: httpsProxy is absent, httpProxy is
    // ignored for the https target, the request connects directly and one WARN is emitted
    @TestCase
    func crossSchemeProxyIgnoredWarnH2(): Unit {
        let target = hpaStartSrv(true, alpn: ["h2"])
        let cap = WarnCapturingLogger()
        var cCfg = TlsClientConfig()
        cCfg.verifyMode = CustomCA(X509Certificate.decodeFromPem(
            String.fromUtf8(readToEnd(File("data/root_rsa.cer", Read)))).map({c => c}))
        cCfg.supportedAlpnProtocols = ["h2"]
        let c = ClientBuilder().httpProxy(UNREACHABLE_PROXY)
            .tlsConfig(cCfg).logger(cap).readTimeout(3 * Duration.second).build()
        let resp = c.get("https://127.0.0.1:${target.port}/")
        @Expect(resp.status, 200)
        @Expect(bodyAsString(resp.body), "target-ok")
        @Expect(cap.warns.size, 1)
        @Expect(cap.warns[0].contains("[HttpClient2#request]"), true)
        @Expect(cap.warns[0].contains("does not apply to https targets"), true)
        c.close(); target.close()
    }
}
