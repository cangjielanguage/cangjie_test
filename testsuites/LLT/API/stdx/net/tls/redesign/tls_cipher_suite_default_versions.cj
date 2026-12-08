/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// DEPENDENCE: ../files
// EXEC: %compiler %import-cangjie-stdx  %cmp_opt -o %output %f %cmp_utest_opt
// RUN-EXEC: %set_stdx_path %run %run_opt %output %run_utest_opt %run_args

/*
 * Test description:
 *      supportedCipherSuites pinned for a TLS version must also take effect
 *      when supportedVersions is left empty (default = all versions enabled).
 *      Previously the pin was silently ignored on the default multi-version
 *      path: both ends pinning TLS_AES_128_GCM_SHA256 still negotiated
 *      TLS_AES_256_GCM_SHA384, and ends with disjoint pins still completed a
 *      TLS 1.3 handshake (cangjie_stdx issue 565).
 * Test API:
 *      public mut prop supportedCipherSuites: Map<TlsVersion, Array<String>>
 *      public mut prop supportedVersions: Array<TlsVersion>
 *      public prop handshakeResult: ?TlsHandshakeResult
 */

import std.collection.*
import std.net.*
import std.sync.*
import stdx.net.tls.*
import stdx.net.tls.common.*
import stdx.crypto.x509.X509Certificate
import stdx.crypto.keys.*
import std.fs.*
import std.unittest.*
import std.unittest.testmacro.*

const AES128_GCM_SHA256 = "TLS_AES_128_GCM_SHA256"
const AES256_GCM_SHA384 = "TLS_AES_256_GCM_SHA384"

// Server handshake result: negotiated suite + version, or the exception message.
struct HandshakeOutcome {
    let failed: Bool
    let detail: String

    init(failed: Bool, detail: String) {
        this.failed = failed
        this.detail = detail
    }
}

func tlsServerTask(port: AtomicUInt16, suites: Map<TlsVersion, Array<String>>,
    versions: ?Array<TlsVersion>): HandshakeOutcome {
    try {
        let cert = X509Certificate.decodeFromPem(String.fromUtf8(File.readFrom("./files/end_ecdsa.cer")))
        let key = GeneralPrivateKey.decodeFromPem(String.fromUtf8(File.readFrom("./files/end_ecdsa_private_key.pem")))
        var serverConf = TlsServerConfig(cert, key)
        if (let Some(v) <- versions) {
            serverConf.supportedVersions = v
        }
        for ((version, pinned) in suites) {
            serverConf.supportedCipherSuites[version] = pinned
        }
        try (server = TcpServerSocket(bindAt: 0)) {
            server.bind()
            port.store((server.localAddress as IPSocketAddress)?.port ?? 0)
            try (client = server.accept()) {
                try (tls = TlsSocket.server(client, serverConfig: serverConf)) {
                    tls.handshake()
                    let result = tls.handshakeResult.getOrThrow()
                    return HandshakeOutcome(false, "${result.cipherSuite}|${result.version}")
                }
            }
        }
    } catch (e: Exception) {
        return HandshakeOutcome(true, e.message)
    }
    return HandshakeOutcome(true, "unreachable")
}

func tlsClientTask(port: UInt16, suites: Map<TlsVersion, Array<String>>,
    versions: ?Array<TlsVersion>): HandshakeOutcome {
    try {
        var clientConf = TlsClientConfig()
        clientConf.verifyMode = TrustAll
        if (let Some(v) <- versions) {
            clientConf.supportedVersions = v
        }
        for ((version, pinned) in suites) {
            clientConf.supportedCipherSuites[version] = pinned
        }
        try (clientTcp = TcpSocket("127.0.0.1", port)) {
            clientTcp.connect()
            try (tls = TlsSocket.client(clientTcp, clientConfig: clientConf)) {
                tls.handshake()
                let result = tls.handshakeResult.getOrThrow()
                return HandshakeOutcome(false, "${result.cipherSuite}|${result.version}")
            }
        }
    } catch (e: Exception) {
        return HandshakeOutcome(true, e.message)
    }
    return HandshakeOutcome(true, "unreachable")
}

func pin(suites: Array<(TlsVersion, Array<String>)>): Map<TlsVersion, Array<String>> {
    let map = HashMap<TlsVersion, Array<String>>()
    for ((version, pinned) in suites) {
        map.add(version, pinned)
    }
    map
}

@Test
class TlsCipherSuiteDefaultVersionsTest {
    // Both ends pin one TLS 1.3 suite while supportedVersions stays empty:
    // the pinned suite must be negotiated exactly (guard for issue 565).
    @TestCase
    func testCipherPinV13ExactSuiteOnDefaultVersions(): Unit {
        let port = AtomicUInt16(0)
        let suites = pin([(TlsVersion.V1_3, [AES128_GCM_SHA256])])
        let f = spawn {
            tlsServerTask(port, suites, None)
        }
        while (port.load() == 0) {}
        let client = tlsClientTask(port.load(), suites, None)
        let server = f.get()
        println("client: ${client.detail}")
        println("server: ${server.detail}")
        @Assert(!client.failed)
        @Assert(!server.failed)
        @Assert(client.detail == "${AES128_GCM_SHA256}|${TlsVersion.V1_3}")
        @Assert(server.detail == "${AES128_GCM_SHA256}|${TlsVersion.V1_3}")
    }

    // Disjoint TLS 1.3 pins with default versions must fail the TLS 1.3
    // negotiation (guard for issue 565, no shared cipher).
    @TestCase
    func testCipherPinV13DisjointOnDefaultVersionsFails(): Unit {
        let port = AtomicUInt16(0)
        let clientSuites = pin([(TlsVersion.V1_3, [AES128_GCM_SHA256])])
        let serverSuites = pin([(TlsVersion.V1_3, [AES256_GCM_SHA384])])
        let f = spawn {
            tlsServerTask(port, serverSuites, None)
        }
        while (port.load() == 0) {}
        let client = tlsClientTask(port.load(), clientSuites, None)
        let server = f.get()
        println("client: ${client.detail}")
        println("server: ${server.detail}")
        @Assert(client.failed)
        @Assert(server.failed)
    }
}
