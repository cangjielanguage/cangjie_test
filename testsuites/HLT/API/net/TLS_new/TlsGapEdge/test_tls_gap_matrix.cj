/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 2
// EXEC: %compiler %import-cangjie-stdx %cmp_opt %link_openssl %f -o %output %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt --parallel=false 

import stdx.net.tls.*
import stdx.net.tls.common.*
import stdx.crypto.x509.*
import stdx.crypto.keys.*
import stdx.crypto.common.*
import std.net.*
import std.fs.*
import std.io.*
import std.time.*
import std.sync.*
import std.collection.*
import std.convert.*
import std.unittest.*
import std.unittest.testmacro.*

class BoxG {
    var v: String = ""
}

class BoxIG {
    var v: Int64 = 0
}

func gapPem(name: String): String {
    return String.fromUtf8(readToEnd(File("data/${name}", Read)))
}

func gapBaseServerConf(): TlsServerConfig {
    return TlsServerConfig(X509Certificate.decodeFromPem(gapPem("end_rsa.cer")),
        GeneralPrivateKey.decodeFromPem(gapPem("end_rsa_private_key.pem")))
}

func gapRootCA(): CertificateVerifyMode {
    return CustomCA(X509Certificate.decodeFromPem(gapPem("root_rsa.cer")).map({ c => c }))
}

func gapExchange(srvFactory: () -> TlsServerConfig,
        cliFactory: () -> TlsClientConfig,
        hsTimeout: ?Duration): (String, String) {
    let listener = TcpServerSocket(bindAt: 0)
    listener.bind()
    let serverConf = srvFactory()
    let srvBox = BoxG()
    let srvDone = AtomicBool(false)
    spawn {
        try {
            let tcp = listener.accept()
            let ts = TlsSocket.server(tcp, serverConfig: serverConf)
            let r = ts.handshake()
            ts.write("ok".toArray())
            ts.flush()
            srvBox.v = "OK ver=${r.version} cipher=${r.cipherSuite}"
            try { ts.close() } catch (e: Exception) { () }
        } catch (e: Exception) {
            srvBox.v = "EXC ${e}"
        }
        srvDone.store(true)
    }
    let portBox = BoxIG()
    while (portBox.v == 0) {
        sleep(Duration.millisecond)
        let t = listener.localAddress.toString()
        match (t.lastIndexOf(":")) {
            case Some(i) => portBox.v = Int64.parse(t[i + 1..])
            case None => ()
        }
    }
    let cliBox = BoxG()
    let cliDone = AtomicBool(false)
    let clientConf = cliFactory()
    spawn {
        try {
            let tcp = TcpSocket("127.0.0.1", UInt16(portBox.v))
            tcp.connect()
            let tc = TlsSocket.client(tcp, clientConfig: clientConf)
            var hsRes = ""
            match (hsTimeout) {
                case Some(d) =>
                    let r = tc.handshake(timeout: d)
                    hsRes = "ver=${r.version} cipher=${r.cipherSuite}"
                case None =>
                    let r = tc.handshake()
                    hsRes = "ver=${r.version} cipher=${r.cipherSuite}"
            }
            tc.readTimeout = Some(Duration.millisecond * 800)
            let buf = Array<Byte>(16, repeat: 0)
            let n = tc.read(buf)
            cliBox.v = "OK ${hsRes} resp=${String.fromUtf8(buf[0..n])}"
            try { tc.close() } catch (e: Exception) { () }
        } catch (e: Exception) {
            cliBox.v = "EXC ${e}"
        }
        cliDone.store(true)
    }
    var waited = 0
    while ((!cliDone.load() || !srvDone.load()) && waited < 120) {
        sleep(Duration.millisecond * 100)
        waited += 1
    }
    if (!cliDone.load()) { cliBox.v = "HANG" }
    if (!srvDone.load()) { srvBox.v = "HANG" }
    return (cliBox.v, srvBox.v)
}

func gapCliDefault(): () -> TlsClientConfig {
    return { =>
        var cfg = TlsClientConfig()
        cfg.verifyMode = gapRootCA()
        cfg
    }
}

func gapSrvVersions(versions: Array<TlsVersion>): () -> TlsServerConfig {
    return { =>
        var cfg = gapBaseServerConf()
        cfg.supportedVersions = versions
        cfg
    }
}

func gapCliVersions(versions: Array<TlsVersion>): () -> TlsClientConfig {
    return { =>
        var cfg = TlsClientConfig()
        cfg.verifyMode = gapRootCA()
        cfg.supportedVersions = versions
        cfg
    }
}

func gapSrvCiphers(v: TlsVersion, suites: Array<String>): () -> TlsServerConfig {
    return { =>
        var cfg = gapBaseServerConf()
        cfg.supportedVersions = [v]
        cfg.supportedCipherSuites[v] = suites
        cfg
    }
}

func gapCliCiphers(v: TlsVersion, suites: Array<String>): () -> TlsClientConfig {
    return { =>
        var cfg = TlsClientConfig()
        cfg.verifyMode = gapRootCA()
        cfg.supportedVersions = [v]
        cfg.supportedCipherSuites[v] = suites
        cfg
    }
}

func gapSrvCiphersNoVer(suites: Array<String>): () -> TlsServerConfig {
    return { =>
        var cfg = gapBaseServerConf()
        cfg.supportedCipherSuites[TlsVersion.V1_3] = suites
        cfg
    }
}

func gapCliCiphersNoVer(suites: Array<String>): () -> TlsClientConfig {
    return { =>
        var cfg = TlsClientConfig()
        cfg.verifyMode = gapRootCA()
        cfg.supportedCipherSuites[TlsVersion.V1_3] = suites
        cfg
    }
}

@Test
class TestTlsGapMatrix {
    @TestCase
    func tlcpBothSidesTerminates(): Unit {
        let (c, _) = gapExchange(gapSrvVersions([TlsVersion.TLCP]), gapCliVersions([TlsVersion.TLCP]), None)
        @Expect(c.contains("HANG"), false)
    }

    @TestCase
    func versionNoIntersectionFailsFast(): Unit {
        let (c, _) = gapExchange(gapSrvVersions([TlsVersion.V1_3]), gapCliVersions([TlsVersion.V1_2]), None)
        @Expect(c.contains("protocol version") || c.contains("handshake failed"), true)
        @Expect(c.contains("HANG"), false)
    }

    @TestCase
    func cipherNoIntersectionV13Fails(): Unit {
        let (c, _) = gapExchange(
            gapSrvCiphersNoVer(["ECDHE-RSA-AES256-GCM-SHA384"]),
            gapCliCiphersNoVer(["ECDHE-RSA-AES128-GCM-SHA256"]), None)
        @Expect(c.contains("OK"), false)
    }

    @TestCase
    func cipherExactPinV12Honored(): Unit {
        let (c, _) = gapExchange(
            gapSrvCiphers(TlsVersion.V1_2, ["ECDHE-RSA-AES256-GCM-SHA384"]),
            gapCliCiphers(TlsVersion.V1_2, ["ECDHE-RSA-AES256-GCM-SHA384"]), None)
        @Expect(c.contains("ECDHE-RSA-AES256-GCM-SHA384"), true)
    }

    @TestCase
    func cipherExactPinV13Ignored(): Unit {
        let (c, _) = gapExchange(
            gapSrvCiphersNoVer(["TLS_AES_128_GCM_SHA256"]),
            gapCliCiphersNoVer(["TLS_AES_128_GCM_SHA256"]), None)
        @Expect(c.contains("TLS_AES_128_GCM_SHA256"), true)
    }

    @TestCase
    func cipherExactPinV13WithVersionPinHonored(): Unit {
        let (c, _) = gapExchange(
            gapSrvCiphers(TlsVersion.V1_3, ["TLS_AES_128_GCM_SHA256"]),
            gapCliCiphers(TlsVersion.V1_3, ["TLS_AES_128_GCM_SHA256"]), None)
        @Expect(c.contains("TLS_AES_128_GCM_SHA256"), true)
    }

    @TestCase
    func allSupportedNonEmpty(): Unit {
        let all = CipherSuite.allSupported
        var hasKnown = false
        for (cs in all) {
            let s = cs.toString()
            if (s.contains("AES") || s.contains("SHA")) { hasKnown = true }
        }
        @Expect(all.size > 0, true)
        @Expect(hasKnown, true)
    }

    @TestCase
    func securityLevel5Terminates(): Unit {
        let (c, _) = gapExchange(
            { =>
                var cfg = gapBaseServerConf()
                cfg.securityLevel = 5
                cfg
            },
            { =>
                var cfg = TlsClientConfig()
                cfg.verifyMode = gapRootCA()
                cfg.securityLevel = 5
                cfg
            }, None)
        @Expect(c.contains("HANG"), false)
    }

    @TestCase
    func securityLevelOverflowValidated(): Unit {
        var msg = ""
        try {
            var cfg = gapSrvVersions([TlsVersion.V1_2])()
            cfg.securityLevel = 10
        } catch (e: Exception) {
            msg = e.toString()
        }
        @Expect(msg.contains("Invalid securityLevel"), true)
    }

    @TestCase
    func customCaRootChainBuilds(): Unit {
        let (c, _) = gapExchange({ => gapBaseServerConf() }, gapCliDefault(), None)
        @Expect(c.contains("OK"), true)
    }

    @TestCase
    func customCaEndCertAnchorFails(): Unit {
        let (c, _) = gapExchange(
            { => gapBaseServerConf() },
            { =>
                var cfg = TlsClientConfig()
                cfg.verifyMode = CustomCA(X509Certificate.decodeFromPem(gapPem("end_rsa.cer")).map({ cc => cc }))
                cfg
            }, None)
        @Expect(c.contains("certificate verify failed") || c.contains("handshake failed"), true)
    }

    @TestCase
    func customCaUnrelatedAnchorFails(): Unit {
        let (c, _) = gapExchange(
            { => gapBaseServerConf() },
            { =>
                var cfg = TlsClientConfig()
                cfg.verifyMode = CustomCA(X509Certificate.decodeFromPem(gapPem("root_ecdsa.cer")).map({ cc => cc }))
                cfg
            }, None)
        @Expect(c.contains("certificate verify failed") || c.contains("handshake failed"), true)
    }

    @TestCase
    func customVerifyFalseRejectsValidChain(): Unit {
        let (c, _) = gapExchange(
            { => gapBaseServerConf() },
            { =>
                var cfg = TlsClientConfig()
                cfg.verifyMode = CustomVerify({ _ => false })
                cfg
            }, None)
        @Expect(c.contains("certificate verify failed") || c.contains("handshake failed"), true)
    }

    @TestCase
    func customVerifyThrowTerminates(): Unit {
        let (c, _) = gapExchange(
            { => gapBaseServerConf() },
            { =>
                var cfg = TlsClientConfig()
                cfg.verifyMode = CustomVerify({ _ => throw TlsException("verify-boom") })
                cfg
            }, None)
        @Expect(c.contains("HANG"), false)
    }

    @TestCase
    func mtlsRequiredWithClientCertOk(): Unit {
        let (c, s) = gapExchange(
            { =>
                var cfg = gapBaseServerConf()
                cfg.clientIdentityRequired = TlsClientIdentificationMode.Required
                cfg.verifyMode = gapRootCA()
                cfg
            },
            { =>
                var cfg = TlsClientConfig()
                cfg.verifyMode = gapRootCA()
                let arr = ArrayList<Certificate>()
                for (x in X509Certificate.decodeFromPem(gapPem("end_rsa.cer"))) { arr.add(x) }
                cfg.certificate = Some((arr.toArray(), GeneralPrivateKey.decodeFromPem(gapPem("end_rsa_private_key.pem"))))
                cfg
            }, None)
        @Expect(c.contains("OK"), true)
        @Expect(s.contains("OK"), true)
    }

    @TestCase
    func mtlsOptionalAnonymousOk(): Unit {
        let (c, _) = gapExchange(
            { =>
                var cfg = gapBaseServerConf()
                cfg.clientIdentityRequired = TlsClientIdentificationMode.Optional
                cfg
            },
            gapCliDefault(), None)
        @Expect(c.contains("OK"), true)
    }

    @TestCase
    func handshakeTimeoutRaisesOnSilentServer(): Unit {
        let listener = TcpServerSocket(bindAt: 0)
        listener.bind()
        spawn {
            while (true) {
                try {
                    let tcp = listener.accept()
                    spawn {
                        sleep(Duration.second * 5)
                        try { tcp.close() } catch (e: Exception) { () }
                    }
                } catch (e: Exception) { return }
            }
        }
        let portBox = BoxIG()
        while (portBox.v == 0) {
            sleep(Duration.millisecond)
            let t = listener.localAddress.toString()
            match (t.lastIndexOf(":")) {
                case Some(i) => portBox.v = Int64.parse(t[i + 1..])
                case None => ()
            }
        }
        let cliBox = BoxG()
        let done = AtomicBool(false)
        spawn {
            try {
                let tcp = TcpSocket("127.0.0.1", UInt16(portBox.v))
                tcp.connect()
                var cfg = TlsClientConfig()
                cfg.verifyMode = TrustAll
                let tc = TlsSocket.client(tcp, clientConfig: cfg)
                let _ = tc.handshake(timeout: Duration.millisecond * 300)
                cliBox.v = "OK-UNEXPECTED"
            } catch (e: Exception) {
                cliBox.v = "EXC ${e}"
            }
            done.store(true)
        }
        var w = 0
        while (!done.load() && w < 60) {
            sleep(Duration.millisecond * 100)
            w += 1
        }
        @Expect(done.load(), true)
        @Expect(cliBox.v.contains("OK-UNEXPECTED"), false)
    }
}
