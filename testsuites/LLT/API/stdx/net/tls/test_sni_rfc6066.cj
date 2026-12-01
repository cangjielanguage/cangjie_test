/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// DEPENDENCE: ./files
// EXEC: %compiler %import-cangjie-stdx  %cmp_opt %cmp_utest_opt -o %n.%suffix %f
// RUN-EXEC: %set_stdx_path %run %run_opt %n.%suffix %run_utest_opt %run_args

/*
 * Test description: RFC 6066 section 3 requires that an SNI 'HostName' is a
 * DNS name without a trailing dot and that literal IP addresses are not
 * permitted as SNI. A client must not send SNI when 'serverName' is an IP
 * literal and must strip trailing dots before sending, while the certificate
 * verification keeps consuming the original value (issue 442).
 *
 * Test API:
 *		prop TlsClientConfig.serverName: ?String
 *		func TlsSocket.handshake(): TlsHandshakeResult
 *		prop TlsHandshakeResult.serverName: String
 */

import std.net.*
import std.fs.*
import std.io.*
import std.time.*
import std.sync.*
import stdx.net.tls.*
import stdx.net.tls.common.*
import stdx.crypto.x509.X509Certificate
import stdx.crypto.keys.*

/*
 * One-shot raw TLS server which records the SNI 'HostName' received
 * from the client during the handshake.
 */
class SniRecorder {
    private var observedName = ""
    private let handshakeFinished = AtomicBool(false)

    func observed(): String {
        observedName
    }

    func waitFinished(): Bool {
        var waited: Int64 = 0
        while (!handshakeFinished.load() && waited < 5000) {
            sleep(Duration.millisecond * 50)
            waited += 50
        }
        handshakeFinished.load()
    }

    func start(): UInt16 {
        let serverCert = String.fromUtf8(readToEnd(File("./files/end_rsa.cer", Read)))
        let serverKey = String.fromUtf8(readToEnd(File("./files/end_rsa_private_key.pem", Read)))
        let serverConfig = TlsServerConfig(X509Certificate.decodeFromPem(serverCert),
            GeneralPrivateKey.decodeFromPem(serverKey))

        let tcpServer = TcpServerSocket(bindAt: 0)
        tcpServer.bind()
        let port = (tcpServer.localAddress as IPSocketAddress).getOrThrow().port
        spawn {
            try {
                let conn = tcpServer.accept()
                let tlsConn = TlsSocket.server(conn, serverConfig: serverConfig)
                let result = tlsConn.handshake()
                observedName = result.serverName
                handshakeFinished.store(true)
                sleep(Duration.millisecond * 200)
                try {
                    tlsConn.close()
                } catch (e: Exception) {
                }
                conn.close()
            } catch (e: Exception) {
            }
            handshakeFinished.store(true)
            try {
                tcpServer.close()
            } catch (e: Exception) {
            }
        }
        port
    }
}

func connectTo(port: UInt16, serverName!: String, customCa!: Bool = false): Bool {
    let tcpClient = TcpSocket("127.0.0.1", port)
    tcpClient.connect()

    var clientConfig = TlsClientConfig()
    if (customCa) {
        let pem = String.fromUtf8(readToEnd(File("./files/root_rsa.cer", Read)))
        clientConfig.verifyMode = CustomCA(X509Certificate.decodeFromPem(pem).map({c => c}))
    } else {
        clientConfig.verifyMode = TrustAll
    }
    clientConfig.serverName = serverName

    let tlsClient = TlsSocket.client(tcpClient, clientConfig: clientConfig)
    var success = false
    try {
        tlsClient.handshake()
        success = true
    } catch (e: Exception) {
    }
    try {
        tlsClient.close()
    } catch (e: Exception) {
    }
    tcpClient.close()
    success
}

@Test
class Test_SniRfc6066 {
    @TestCase
    func testSniNotSentForIpv4Literal(): Unit {
        let recorder = SniRecorder()
        let port = recorder.start()
        sleep(Duration.millisecond * 100)
        let handshakeSucceeded = connectTo(port, serverName: "127.0.0.1")

        @Expect(recorder.waitFinished(), true)
        @Expect(handshakeSucceeded, true)
        @Expect(recorder.observed(), "")
    }

    @TestCase
    func testSniNotSentForIpv6Literal(): Unit {
        let recorder = SniRecorder()
        let port = recorder.start()
        sleep(Duration.millisecond * 100)
        let handshakeSucceeded = connectTo(port, serverName: "::1")

        @Expect(recorder.waitFinished(), true)
        @Expect(handshakeSucceeded, true)
        @Expect(recorder.observed(), "")
    }

    @TestCase
    func testSniNotSentForBracketedIpv6Literal(): Unit {
        let recorder = SniRecorder()
        let port = recorder.start()
        sleep(Duration.millisecond * 100)
        let handshakeSucceeded = connectTo(port, serverName: "[::1]")

        @Expect(recorder.waitFinished(), true)
        @Expect(handshakeSucceeded, true)
        @Expect(recorder.observed(), "")
    }

    @TestCase
    func testSniTrailingDotStripped(): Unit {
        let recorder = SniRecorder()
        let port = recorder.start()
        sleep(Duration.millisecond * 100)
        let handshakeSucceeded = connectTo(port, serverName: "localhost.")

        @Expect(recorder.waitFinished(), true)
        @Expect(handshakeSucceeded, true)
        @Expect(recorder.observed(), "localhost")
    }

    @TestCase
    func testSniHostnameSentAsIs(): Unit {
        let recorder = SniRecorder()
        let port = recorder.start()
        sleep(Duration.millisecond * 100)
        let handshakeSucceeded = connectTo(port, serverName: "localhost")

        @Expect(recorder.waitFinished(), true)
        @Expect(handshakeSucceeded, true)
        @Expect(recorder.observed(), "localhost")
    }

    @TestCase
    func testSniCasePreserved(): Unit {
        let recorder = SniRecorder()
        let port = recorder.start()
        sleep(Duration.millisecond * 100)
        let handshakeSucceeded = connectTo(port, serverName: "LoCaLhOsT")

        @Expect(recorder.waitFinished(), true)
        @Expect(handshakeSucceeded, true)
        @Expect(recorder.observed(), "LoCaLhOsT")
    }

    /*
     * An IP literal 'serverName' is not sent as SNI but must still be
     * consumed by the certificate verification: end_rsa.cer contains
     * the 127.0.0.1 IP SAN, so a CustomCA verification succeeds only
     * if the original IP literal is verified against the certificate.
     */
    @TestCase
    func testIpv4LiteralStillVerified(): Unit {
        let recorder = SniRecorder()
        let port = recorder.start()
        sleep(Duration.millisecond * 100)
        let handshakeSucceeded = connectTo(port, serverName: "127.0.0.1", customCa: true)

        @Expect(recorder.waitFinished(), true)
        @Expect(handshakeSucceeded, true)
        @Expect(recorder.observed(), "")
    }

    /*
     * The verification must not be skipped for an IP literal 'serverName':
     * 127.0.0.2 does not match the certificate SAN, so the handshake fails.
     */
    @TestCase
    func testIpv4LiteralVerificationStillRequired(): Unit {
        let recorder = SniRecorder()
        let port = recorder.start()
        sleep(Duration.millisecond * 100)
        let handshakeSucceeded = connectTo(port, serverName: "127.0.0.2", customCa: true)

        @Expect(recorder.waitFinished(), true)
        @Expect(handshakeSucceeded, false)
    }

    /*
     * A trailing-dot 'serverName' is subject to the same trailing-dot
     * normalization on the verification side as the SNI name: the
     * verification must match 'oss.PMS.com.' against the SAN
     * 'oss.PMS.com' and succeed (mirrors Go crypto/x509 matchHostnames,
     * which trims a trailing dot from the host before matching).
     */
    @TestCase
    func testTrailingDotHostnamePassesVerification(): Unit {
        let recorder = SniRecorder()
        let port = recorder.start()
        sleep(Duration.millisecond * 100)
        let handshakeSucceeded = connectTo(port, serverName: "oss.PMS.com.", customCa: true)

        @Expect(recorder.waitFinished(), true)
        @Expect(handshakeSucceeded, true)
        @Expect(recorder.observed(), "oss.PMS.com")
    }
}
