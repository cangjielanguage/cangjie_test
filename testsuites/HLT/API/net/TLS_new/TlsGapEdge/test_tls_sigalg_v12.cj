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
import stdx.net.tls.SignatureAlgorithm as TlsSigAlg
import stdx.crypto.x509.*
import stdx.crypto.keys.*
import stdx.crypto.common.*
import stdx.crypto.digest.*
import std.net.*
import std.fs.*
import std.io.*
import std.time.*
import std.sync.*
import std.collection.*
import std.convert.*
import std.unittest.*
import std.unittest.testmacro.*

class BoxS2 {
    var v: String = ""
}

class BoxI2 {
    var v: Int64 = 0
}

func sigPem(name: String): String {
    return String.fromUtf8(readToEnd(File("data/${name}", Read)))
}

func sigExchange(serverCert: String, serverKey: String,
        modSrv: (TlsServerConfig) -> TlsServerConfig,
        modCli: (TlsClientConfig) -> TlsClientConfig): (String, String) {
    let listener = TcpServerSocket(bindAt: 0)
    listener.bind()
    let certPem = sigPem(serverCert)
    let keyPem = sigPem(serverKey)
    let srvBox = BoxS2()
    let srvDone = AtomicBool(false)
    spawn {
        try {
            let tcp = listener.accept()
            var cfg = TlsServerConfig(X509Certificate.decodeFromPem(certPem),
                GeneralPrivateKey.decodeFromPem(keyPem))
            cfg = modSrv(cfg)
            let ts = TlsSocket.server(tcp, serverConfig: cfg)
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
    let portBox = BoxI2()
    while (portBox.v == 0) {
        sleep(Duration.millisecond)
        let t = listener.localAddress.toString()
        match (t.lastIndexOf(":")) {
            case Some(i) => portBox.v = Int64.parse(t[i + 1..])
            case None => ()
        }
    }
    let cliBox = BoxS2()
    let cliDone = AtomicBool(false)
    spawn {
        try {
            let tcp = TcpSocket("127.0.0.1", UInt16(portBox.v))
            tcp.connect()
            var cfg = TlsClientConfig()
            cfg = modCli(cfg)
            let tc = TlsSocket.client(tcp, clientConfig: cfg)
            let r = tc.handshake()
            tc.readTimeout = Some(Duration.millisecond * 800)
            let buf = Array<Byte>(16, repeat: 0)
            let n = tc.read(buf)
            cliBox.v = "OK ver=${r.version} cipher=${r.cipherSuite} resp=${String.fromUtf8(buf[0..n])}"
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

func v12RsaSrv(): (TlsServerConfig) -> TlsServerConfig {
    return { cfg =>
        var m = cfg
        m.supportedVersions = [TlsVersion.V1_2]
        m
    }
}

func v12CliWithSigalgs(sigalgs: Array<TlsSigAlg>): (TlsClientConfig) -> TlsClientConfig {
    return { cfg =>
        var m = cfg
        m.supportedVersions = [TlsVersion.V1_2]
        m.verifyMode = CustomCA(X509Certificate.decodeFromPem(sigPem("root_rsa.cer")).map({ c => c }))
        m.signatureAlgorithms = sigalgs
        m
    }
}

func v12EcdsaCli(): (TlsClientConfig) -> TlsClientConfig {
    return { cfg =>
        var m = cfg
        m.supportedVersions = [TlsVersion.V1_2]
        m.verifyMode = CustomCA(X509Certificate.decodeFromPem(sigPem("gap_root_ec.cer")).map({ c => c }))
        m.signatureAlgorithms = [TlsSigAlg.SignatureAndHashAlgorithm(SignatureType.ECDSA, HashType.SHA256)]
        m
    }
}

func v12EcdsaSrv(): (TlsServerConfig) -> TlsServerConfig {
    return { cfg =>
        var m = cfg
        m.supportedVersions = [TlsVersion.V1_2]
        m
    }
}

@Test
class TestTlsSigAlgV12 {
    @TestCase
    func sahRsaSha256Honored(): Unit {
        let (c, _) = sigExchange("end_rsa.cer", "end_rsa_private_key.pem",
            v12RsaSrv(),
            v12CliWithSigalgs([TlsSigAlg.SignatureAndHashAlgorithm(SignatureType.RSA, HashType.SHA256)]))
        @Expect(c.contains("OK"), true)
        @Expect(c.contains("V1_2"), true)
    }

    @TestCase
    func sahRsaSha384Honored(): Unit {
        let (c, _) = sigExchange("end_rsa.cer", "end_rsa_private_key.pem",
            v12RsaSrv(),
            v12CliWithSigalgs([TlsSigAlg.SignatureAndHashAlgorithm(SignatureType.RSA, HashType.SHA384)]))
        @Expect(c.contains("OK"), true)
    }

    @TestCase
    func sahSchemeMixedArrayAccepted(): Unit {
        let (c, _) = sigExchange("end_rsa.cer", "end_rsa_private_key.pem",
            v12RsaSrv(),
            v12CliWithSigalgs([
                TlsSigAlg.SignatureAndHashAlgorithm(SignatureType.RSA, HashType.SHA256),
                TlsSigAlg.SignatureScheme(SignatureSchemeType.RSA_PSS_RSAE_SHA256)
            ]))
        @Expect(c.contains("OK"), true)
    }

    @TestCase
    func ecdsaEndToEndFreshChain(): Unit {
        let (c, s) = sigExchange("gap_end_ec.cer", "gap_end_ec_key.pem",
            v12EcdsaSrv(), v12EcdsaCli())
        @Expect(c.contains("OK"), true)
        @Expect(c.contains("V1_2"), true)
        @Expect(c.contains("ECDHE-ECDSA"), true)
        @Expect(s.contains("OK"), true)
    }

    @TestCase
    func ecdsaExpiredCustomVerifyBypass(): Unit {
        let (c, _) = sigExchange("end_ecdsa.cer", "end_ecdsa_private_key.pem",
            v12EcdsaSrv(),
            { cfg =>
                var m = cfg
                m.supportedVersions = [TlsVersion.V1_2]
                m.verifyMode = CustomVerify({ _ => true })
                m.signatureAlgorithms = [TlsSigAlg.SignatureAndHashAlgorithm(SignatureType.ECDSA, HashType.SHA256)]
                m
            })
        @Expect(c.contains("OK"), true)
        @Expect(c.contains("ECDHE-ECDSA"), true)
    }

    @TestCase
    func dsaOnlyNoIntersectionFails(): Unit {
        let (c, _) = sigExchange("end_rsa.cer", "end_rsa_private_key.pem",
            v12RsaSrv(),
            v12CliWithSigalgs([TlsSigAlg.SignatureAndHashAlgorithm(SignatureType.DSA, HashType.SHA256)]))
        @Expect(c.contains("OK"), false)
        @Expect(c.contains("HANG"), false)
    }

    @TestCase
    func sahToStringEqContract(): Unit {
        let a = TlsSigAlg.SignatureAndHashAlgorithm(SignatureType.RSA, HashType.SHA256)
        let b = TlsSigAlg.SignatureAndHashAlgorithm(SignatureType.RSA, HashType.SHA256)
        let d = TlsSigAlg.SignatureAndHashAlgorithm(SignatureType.ECDSA, HashType.SHA256)
        let ts = a.toString()
        @Expect(ts.contains("RSA"), true)
        @Expect(ts.contains("SHA256"), true)
        @Expect(a == b, true)
        @Expect(a != d, true)
    }

    @TestCase
    func serverSessionFromNameEquality(): Unit {
        let s1 = TlsServerSession.fromName("gap-a")
        let s2 = TlsServerSession.fromName("gap-a")
        @Expect(s1.toString() == s2.toString(), true)
    }
}
