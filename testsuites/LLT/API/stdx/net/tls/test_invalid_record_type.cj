/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// DEPENDENCE: ./files
// EXEC: %compiler %import-cangjie-stdx  %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC-PIPE-0: %set_stdx_path %run %run_opt %output %run_utest_opt %run_args 2>&1

/*
 * Test description:
 *      A first record whose content type is not one of the four TLS types must
 *      be answered with a fatal unexpected_message alert and the connection
 *      closed. A first byte with the high bit set used to look like a two-byte
 *      SSLv2 length, so the library waited for a body that never arrived and
 *      neither alerted nor closed (RFC 8446 5.2).
 * Test API:
 *      public func TlsSocket.server(StreamingSocket, TlsServerConfig)
 */

import stdx.net.tls.*
import stdx.net.tls.common.*
import stdx.crypto.x509.*
import stdx.crypto.keys.*
import std.net.*
import std.fs.*
import std.io.*
import std.sync.*
import std.time.*
import std.convert.*

import std.unittest.*

@Test
class TlsInvalidRecordTypeTest {
    @TestCase
    func testUnknownFirstRecordTypeIsRejected(): Unit {
        let listener = TcpServerSocket(bindAt: 0)
        listener.bind()
        spawn {
            while (true) {
                let accepted = try {
                    listener.accept()
                } catch (e: Exception) {
                    return
                }
                spawn {
                    try {
                        let config = TlsServerConfig(
                            X509Certificate.decodeFromPem(
                                String.fromUtf8(readToEnd(File("./files/end_rsa.cer", Read)))),
                            GeneralPrivateKey.decodeFromPem(
                                String.fromUtf8(readToEnd(File("./files/end_rsa_private_key.pem", Read)))))
                        let socket = TlsSocket.server(accepted, serverConfig: config)
                        socket.handshake()
                    } catch (e: Exception) {
                        ()
                    }
                }
            }
        }
        var port: Int64 = 0
        while (port == 0) {
            sleep(Duration.millisecond)
            let address = listener.localAddress.toString()
            match (address.lastIndexOf(":")) {
                case Some(i) => port = Int64.parse(address[i + 1..])
                case None => ()
            }
        }

        let socket = TcpSocket("127.0.0.1", UInt16(port))
        socket.connect()
        // content type 0x99 is not a TLS record type; 0x0301 would be read as an
        // SSLv2 record length if the type byte were not validated first.
        socket.write([0x99, 0x03, 0x01, 0x00, 0x04, 0x64, 0x65, 0x61, 0x64])
        socket.readTimeout = Duration.second * 3

        // fatal alert: level 2, description 10 (unexpected_message)
        let alert = Array<UInt8>(7, repeat: 0)
        var received = 0
        while (received < alert.size) {
            let n = socket.read(alert[received..])
            if (n <= 0) {
                break
            }
            received += n
        }
        @Expect(received, 7)
        @Expect(alert[0], 21)
        @Expect(alert[5], 2)
        @Expect(alert[6], 10)

        // the connection is terminated afterwards
        var closed = false
        try {
            let buffer = Array<UInt8>(16, repeat: 0)
            closed = socket.read(buffer) == 0
        } catch (e: Exception) {
            ()
        }
        @Expect(closed, true)
    }

    @TestCase
    func testValidHandshakeUnaffected(): Unit {
        let listener = TcpServerSocket(bindAt: 0)
        listener.bind()
        spawn {
            while (true) {
                let accepted = try {
                    listener.accept()
                } catch (e: Exception) {
                    return
                }
                spawn {
                    try {
                        let config = TlsServerConfig(
                            X509Certificate.decodeFromPem(
                                String.fromUtf8(readToEnd(File("./files/end_rsa.cer", Read)))),
                            GeneralPrivateKey.decodeFromPem(
                                String.fromUtf8(readToEnd(File("./files/end_rsa_private_key.pem", Read)))))
                        let socket = TlsSocket.server(accepted, serverConfig: config)
                        socket.handshake()
                    } catch (e: Exception) {
                        ()
                    }
                }
            }
        }
        var port: Int64 = 0
        while (port == 0) {
            sleep(Duration.millisecond)
            let address = listener.localAddress.toString()
            match (address.lastIndexOf(":")) {
                case Some(i) => port = Int64.parse(address[i + 1..])
                case None => ()
            }
        }
        let raw = TcpSocket("127.0.0.1", UInt16(port))
        raw.connect()
        var config = TlsClientConfig()
        config.verifyMode = TrustAll
        let client = TlsSocket.client(raw, clientConfig: config)
        let info = client.handshake()
        @Expect(info.version, TlsVersion.V1_3)
        client.close()
    }
}
