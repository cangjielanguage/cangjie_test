/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// DEPENDENCE: ./files
// EXEC: %compiler %import-cangjie-stdx  %cmp_opt -o %output %f %cmp_utest_opt
// RUN-EXEC: %set_stdx_path %run %run_opt %output %run_utest_opt %run_args

/*
 * Test description:
 *      A TlsSocket reader must distinguish a clean TLS shutdown (peer sent
 *      close_notify, read returns 0) from a bare TCP FIN (peer closed the
 *      underlying connection without close_notify, read must throw). Treating
 *      both as EOF made TLS truncation undetectable (RFC 8446 section 6.1,
 *      cangjie_stdx issue 557).
 * Test API:
 *      public func TlsSocket.server(StreamingSocket, TlsServerConfig)
 *      public func TlsSocket.client(StreamingSocket, TlsClientConfig)
 *      public prop TlsSocket.socket: StreamingSocket
 */

import stdx.net.tls.*
import stdx.net.tls.common.*
import stdx.crypto.x509.X509Certificate
import stdx.crypto.keys.*
import std.net.*
import std.fs.*
import std.sync.*
import std.unittest.*
import std.unittest.testmacro.*

const PAYLOAD = "HelloWorld12" // 12 bytes

struct ServerOutcome {
    let dataSent: Bool
    let error: String

    init(dataSent: Bool, error: String) {
        this.dataSent = dataSent
        this.error = error
    }
}

struct ClientOutcome {
    let total: Int64
    let cleanEof: Bool
    let readError: String

    init(total: Int64, cleanEof: Bool, readError: String) {
        this.total = total
        this.cleanEof = cleanEof
        this.readError = readError
    }
}

struct ServerReadOutcome {
    let total: Int64
    let cleanEof: Bool
    let readError: String

    init(total: Int64, cleanEof: Bool, readError: String) {
        this.total = total
        this.cleanEof = cleanEof
        this.readError = readError
    }
}

// Server side reads until EOF; the peer decides how to shut down.
func tlsServerReadTask(port: AtomicUInt16): ServerReadOutcome {
    var total: Int64 = 0
    var cleanEof = false
    var readError = ""
    try {
        let cert = X509Certificate.decodeFromPem(String.fromUtf8(File.readFrom("./files/end_ecdsa.cer")))
        let key = GeneralPrivateKey.decodeFromPem(String.fromUtf8(File.readFrom("./files/end_ecdsa_private_key.pem")))
        var serverConf = TlsServerConfig(cert, key)
        try (server = TcpServerSocket(bindAt: 0)) {
            server.bind()
            port.store((server.localAddress as IPSocketAddress)?.port ?? 0)
            try (client = server.accept()) {
                try (tls = TlsSocket.server(client, serverConfig: serverConf)) {
                    try {
                        tls.handshake()
                        let buf = Array<Byte>(4096, repeat: 0)
                        while (true) {
                            let n = tls.read(buf)
                            if (n <= 0) {
                                cleanEof = true
                                break
                            }
                            total += n
                        }
                    } catch (e: Exception) {
                        readError = e.message
                    }
                }
            }
        }
    } catch (e: Exception) {
        if (readError == "") {
            readError = "unexpected: ${e.message}"
        }
    }
    return ServerReadOutcome(total, cleanEof, readError)
}

// Client writes the payload, then either shuts TLS down properly or closes
// the underlying TCP connection abruptly (bare FIN from the client side).
func tlsClientWriteTask(port: UInt16, abrupt: Bool): Bool {
    var sent = false
    try {
        try (tcp = TcpSocket("127.0.0.1", port)) {
            tcp.connect()
            var clientConf = TlsClientConfig()
            clientConf.verifyMode = TrustAll
            try (tls = TlsSocket.client(tcp, clientConfig: clientConf)) {
                tls.handshake()
                tls.write(PAYLOAD.toArray())
                sent = true
                if (abrupt) {
                    tls.socket.close()
                }
            }
        }
    } catch (e: Exception) {
        // after an abrupt underlying close the TlsSocket close itself may fail,
        // which is expected noise; data was already written
    }
    return sent
}

func tlsServerTask(port: AtomicUInt16, abrupt: Bool): ServerOutcome {
    var dataSent = false
    var error = ""
    try {
        let cert = X509Certificate.decodeFromPem(String.fromUtf8(File.readFrom("./files/end_ecdsa.cer")))
        let key = GeneralPrivateKey.decodeFromPem(String.fromUtf8(File.readFrom("./files/end_ecdsa_private_key.pem")))
        var serverConf = TlsServerConfig(cert, key)
        try (server = TcpServerSocket(bindAt: 0)) {
            server.bind()
            port.store((server.localAddress as IPSocketAddress)?.port ?? 0)
            try (client = server.accept()) {
                try (tls = TlsSocket.server(client, serverConfig: serverConf)) {
                    tls.handshake()
                    tls.write(PAYLOAD.toArray())
                    dataSent = true
                    if (abrupt) {
                        // close the underlying TCP connection without a TLS
                        // shutdown, so no close_notify alert is sent
                        tls.socket.close()
                    }
                }
            }
        }
    } catch (e: Exception) {
        // after an abrupt underlying close the TlsSocket close itself may fail,
        // which is expected noise; only record failures before data was sent
        if (!abrupt || !dataSent) {
            error = e.message
        }
    }
    return ServerOutcome(dataSent, error)
}

func tlsClientTask(port: UInt16): ClientOutcome {
    var total: Int64 = 0
    var cleanEof = false
    var readError = ""
    try {
        try (tcp = TcpSocket("127.0.0.1", port)) {
            tcp.connect()
            var clientConf = TlsClientConfig()
            clientConf.verifyMode = TrustAll
            try (tls = TlsSocket.client(tcp, clientConfig: clientConf)) {
                try {
                    tls.handshake()
                    let buf = Array<Byte>(4096, repeat: 0)
                    while (true) {
                        let n = tls.read(buf)
                        if (n <= 0) {
                            cleanEof = true
                            break
                        }
                        total += n
                    }
                } catch (e: Exception) {
                    readError = e.message
                }
            }
        }
    } catch (e: Exception) {
        // close-time failure after a broken read is expected; keep the
        // read-time error as the primary signal
        if (readError == "") {
            readError = "unexpected: ${e.message}"
        }
    }
    return ClientOutcome(total, cleanEof, readError)
}

@Test
class TlsCloseNotifyTruncationTest {
    // A shutdown with close_notify stays a clean EOF: read returns 0.
    @TestCase
    func testCleanShutdownReturnsEof(): Unit {
        let port = AtomicUInt16(0)
        let f = spawn {
            tlsServerTask(port, false)
        }
        while (port.load() == 0) {}
        let client = tlsClientTask(port.load())
        let server = f.get()
        println("client: total=${client.total} cleanEof=${client.cleanEof} err=${client.readError}")
        println("server: dataSent=${server.dataSent} err=${server.error}")
        @Assert(server.dataSent)
        @Assert(server.error == "")
        @Assert(client.total == Int64(PAYLOAD.size))
        @Assert(client.cleanEof)
        @Assert(client.readError == "")
    }

    // A bare FIN without close_notify must not look like a clean EOF: read
    // throws with a message pointing out the missing close_notify (guard for
    // issue 557).
    @TestCase
    func testBareFinWithoutCloseNotifyThrows(): Unit {
        let port = AtomicUInt16(0)
        let f = spawn {
            tlsServerTask(port, true)
        }
        while (port.load() == 0) {}
        let client = tlsClientTask(port.load())
        let server = f.get()
        println("client: total=${client.total} cleanEof=${client.cleanEof} err=${client.readError}")
        println("server: dataSent=${server.dataSent} err=${server.error}")
        @Assert(server.dataSent)
        @Assert(!client.cleanEof)
        @Assert(client.total == Int64(PAYLOAD.size))
        @Assert(client.readError != "")
        @Assert(client.readError.contains("close_notify"))
    }

    // Server-side reader: a client that shuts TLS down properly yields a
    // clean EOF.
    @TestCase
    func testServerReadCleanShutdownEof(): Unit {
        let port = AtomicUInt16(0)
        let f = spawn {
            tlsServerReadTask(port)
        }
        while (port.load() == 0) {}
        let sent = tlsClientWriteTask(port.load(), false)
        let server = f.get()
        println("server: total=${server.total} cleanEof=${server.cleanEof} err=${server.readError}")
        @Assert(sent)
        @Assert(server.total == Int64(PAYLOAD.size))
        @Assert(server.cleanEof)
        @Assert(server.readError == "")
    }

    // Server-side reader: a client closing the underlying TCP without
    // close_notify must not look like a clean EOF (shared SslReadFailed read
    // path covers the server side too).
    @TestCase
    func testServerReadBareFinFromPeerThrows(): Unit {
        let port = AtomicUInt16(0)
        let f = spawn {
            tlsServerReadTask(port)
        }
        while (port.load() == 0) {}
        let sent = tlsClientWriteTask(port.load(), true)
        let server = f.get()
        println("server: total=${server.total} cleanEof=${server.cleanEof} err=${server.readError}")
        @Assert(sent)
        @Assert(server.total == Int64(PAYLOAD.size))
        @Assert(!server.cleanEof)
        @Assert(server.readError.contains("close_notify"))
    }
}
