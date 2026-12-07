/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// DEPENDENCE: ../../tls/files
// DEPENDENCE: ../../../../asan
// EXEC: %compiler %import-cangjie-stdx  %cmp_opt %compile_lib_opt asan/asanGC.cj -o asan.%middle
// EXEC: %compiler %import-cangjie-stdx  %cmp_opt %f asan.%middle -o %output %cmp_utest_opt
// RUN-EXEC-PIPE-0: %set_stdx_path %run %run_opt %output %run_utest_opt %run_args 2>&1

/*
 * Test description: RFC 6066 section 3 requires that an SNI 'HostName' is a
 * DNS name without a trailing dot and that literal IP addresses are not
 * permitted as SNI. When an https URL host is an IP literal the client must
 * not send SNI, a trailing dot in the URL host must be stripped before
 * sending (issue 442).
 *
 * Test API:
 *		class Client
 *		func ClientBuilder.tlsConfig(config: TlsConfig): ClientBuilder
 *		func ClientBuilder.readTimeout(timeout: Duration): ClientBuilder
 *		func Client.get(url: String): HttpResponse
 *		prop TlsClientConfig.serverName: ?String
 */

package tests.client

import stdx.net.http.*
import std.net.*
import std.io.*
import std.fs.*
import std.time.*
import std.sync.*
import stdx.net.tls.*
import stdx.net.tls.common.*
import stdx.crypto.x509.*
import stdx.crypto.keys.*
import std.unittest.*
import std.unittest.testmacro.*
import {asan.*}

class SniBox {
    var observed = "<not-observed>"
    var done = AtomicBool(false)
}

func readCert(name: String): String {
    String.fromUtf8(readToEnd(File("./files/${name}", Read)))
}

func readBody(resp: HttpResponse): String {
    let buf = Array<UInt8>(10, repeat: 0)
    let len = resp.body.read(buf)
    return String.fromUtf8(buf[..len])
}

/*
 * Starts a one-shot raw TLS server which records the SNI 'HostName' received
 * from the client and answers a minimal HTTP/1.1 response, then performs an
 * https request for the given URL host. Returns the response body and the
 * SNI observed by the server.
 */
func observeSni(host: String, serverName!: ?String = None): (String, String) {
    let listener = TcpServerSocket(bindAt: 0)
    listener.bind()
    let port = (listener.localAddress as IPSocketAddress).getOrThrow().port
    let box = SniBox()
    spawn {
        try {
            let tcp = listener.accept()
            let cfg = TlsServerConfig(X509Certificate.decodeFromPem(readCert("end_rsa.cer")),
                GeneralPrivateKey.decodeFromPem(readCert("end_rsa_private_key.pem")))
            let ts = TlsSocket.server(tcp, serverConfig: cfg)
            let r = ts.handshake()
            box.observed = r.serverName
            let buf = Array<UInt8>(8192, repeat: 0)
            var head = ""
            while (!head.contains("\r\n\r\n")) {
                let n = ts.read(buf)
                if (n <= 0) {
                    break
                }
                head = head + String.fromUtf8(buf[0..n])
            }
            ts.write("HTTP/1.1 200 OK\r\nContent-Length: 2\r\n\r\nok".toArray())
            ts.flush()
            sleep(Duration.millisecond * 200)
            try {
                ts.close()
            } catch (e: Exception) {
            }
        } catch (e: Exception) {
        }
        box.done.store(true)
    }
    sleep(Duration.millisecond * 100)

    var ccfg = TlsClientConfig()
    ccfg.verifyMode = TrustAll
    if (let Some(name) <- serverName) {
        ccfg.serverName = Some(name)
    }
    let client = ClientBuilder().tlsConfig(ccfg).readTimeout(5 * Duration.second).build()
    var body = ""
    try {
        let resp = client.get("https://${host}:${port}/b")
        body = readBody(resp)
    } catch (e: Exception) {
    }
    client.close()

    var waited: Int64 = 0
    while (!box.done.load() && waited < 5000) {
        sleep(Duration.millisecond * 50)
        waited += 50
    }
    listener.close()
    (body, box.observed)
}

@Test
class TestSniRfc6066 {
    @TestCase
    func ipLiteralUrlHostSendsNoSni(): Unit {
        let (body, sni) = observeSni("127.0.0.1")
        @Assert(body, "ok")
        @Expect(sni, "")
    }

    @TestCase
    func hostnameUrlHostSniSent(): Unit {
        let (body, sni) = observeSni("localhost")
        @Assert(body, "ok")
        @Expect(sni, "localhost")
    }

    @TestCase
    func trailingDotUrlHostSniStripped(): Unit {
        // glibc /etc/hosts matching is exact, so the dotted 'localhost.' is only
        // resolvable when the environment DNS answers it; on hosts where it is
        // not (CI gates time out on the query) degrade to a skip: the trailing
        // dot stripping is covered deterministically by the case below without
        // any DNS resolution.
        if (IPAddress.resolve("localhost.").size == 0) {
            println("SKIP trailingDotUrlHostSniStripped: 'localhost.' is not resolvable in this environment")
            return
        }
        let (body, sni) = observeSni("localhost.")
        @Assert(body, "ok")
        @Expect(sni, "localhost")
        asanGC()
    }

    @TestCase
    func explicitServerNameTrailingDotStripped(): Unit {
        // Deterministic companion of the trailing-dot URL case: an IP-literal
        // URL is resolved via tryParse (no DNS at all) and the trailing-dot
        // name is supplied explicitly as the SNI server name, which the TLS
        // layer must strip before sending (issue 442).
        let (body, sni) = observeSni("127.0.0.1", serverName: Some("localhost."))
        @Assert(body, "ok")
        @Expect(sni, "localhost")
        asanGC()
    }
}
