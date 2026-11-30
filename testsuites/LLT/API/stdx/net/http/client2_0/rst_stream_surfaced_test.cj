/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// DEPENDENCE: ../../tls/files
// EXEC: %compiler %import-cangjie-stdx  %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC-PIPE-0: %set_stdx_path %run %run_opt %output %run_utest_opt %run_args 2>&1

/*
 * Test description:
 *      An in-flight h2 stream reset by the peer (RST_STREAM with a non-NO_ERROR
 *      code) must fail the request right away with the reset cause. A scripted
 *      server sends HEADERS(content-length: 100) + DATA(10 bytes) +
 *      RST_STREAM(INTERNAL_ERROR) and then stops answering; the request used to
 *      wait out the whole read timeout and report a bare "closed" error.
 * Test API:
 *      public func Client.get(String)
 */

package tests.client2_0

import stdx.net.http.*
import stdx.net.tls.*
import stdx.net.tls.common.*
import std.net.*
import std.io.*
import std.collection.*
import std.time.*
import std.sync.*
import std.convert.*
import std.fs.*
import stdx.crypto.x509.*
import stdx.crypto.keys.*

import std.unittest.*

let READ_TIMEOUT: Duration = Duration.second * 6

func tlsServerConfig(): TlsServerConfig {
    let certificate = String.fromUtf8(readToEnd(File("./files/end_rsa.cer", Read)))
    let privateKey = String.fromUtf8(readToEnd(File("./files/end_rsa_private_key.pem", Read)))
    var config = TlsServerConfig(X509Certificate.decodeFromPem(certificate),
        GeneralPrivateKey.decodeFromPem(privateKey))
    config.supportedAlpnProtocols = ["h2"]
    return config
}

func tlsClientConfig(): TlsClientConfig {
    var config = TlsClientConfig()
    config.verifyMode = TrustAll
    config.supportedAlpnProtocols = ["h2"]
    return config
}

class ScriptedH2Server {
    let listener: TcpServerSocket

    init(port: Int64) {
        listener = TcpServerSocket(bindAt: UInt16(port))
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
                        let tls = TlsSocket.server(accepted, serverConfig: tlsServerConfig())
                        tls.handshake()
                        serve(tls)
                    } catch (e: Exception) {
                        ()
                    }
                }
            }
        }
    }

    prop port: Int64 {
        get() {
            var result: Int64 = 0
            while (result == 0) {
                sleep(Duration.millisecond)
                let address = listener.localAddress.toString()
                match (address.lastIndexOf(":")) {
                    case Some(i) => result = Int64.parse(address[i + 1..])
                    case None => ()
                }
            }
            result
        }
    }

    func close(): Unit {
        listener.close()
    }

    private func serve(tls: TlsSocket): Unit {
        // client connection preface
        let preface = Array<UInt8>(24, repeat: 0)
        if (!readExact(tls, preface)) {
            return
        }
        // client SETTINGS
        let (ok, settingsType, _, _, _) = readFrame(tls)
        if (!ok || settingsType != 0x04) {
            return
        }
        writeFrame(tls, 0x04, 0, 0, Array<UInt8>())
        writeFrame(tls, 0x04, 0x01, 0, Array<UInt8>())

        // wait for the request HEADERS
        var streamId: Int64 = 0
        var found = false
        var guard: Int64 = 0
        while (!found && guard < 20) {
            guard += 1
            let (readOk, frameType, _, id, _) = readFrame(tls)
            if (!readOk) {
                return
            }
            if (frameType == 0x01) {
                found = true
                streamId = id
            }
        }
        if (!found) {
            return
        }

        // :status 200 (static index 8) + literal "content-length: 100"
        let headers = ArrayList<UInt8>()
        headers.add(0x88)
        appendLiteral("content-length", "100", headers)
        writeFrame(tls, 0x01, 0x04, streamId, headers.toArray())
        writeFrame(tls, 0x00, 0x00, streamId, "0123456789".toArray())
        let reset = Array<UInt8>(4, repeat: 0)
        reset[3] = 0x02 // INTERNAL_ERROR
        writeFrame(tls, 0x03, 0x00, streamId, reset)
        // stay silent from here on: a correct client does not need the peer's
        // cooperation to surface the reset.
        sleep(Duration.second * 300)
    }

    private func readExact(tls: TlsSocket, buffer: Array<UInt8>): Bool {
        var read = 0
        while (read < buffer.size) {
            let n = tls.read(buffer[read..])
            if (n <= 0) {
                return false
            }
            read += n
        }
        return true
    }

    private func readFrame(tls: TlsSocket): (Bool, UInt8, UInt8, Int64, Array<UInt8>) {
        let header = Array<UInt8>(9, repeat: 0)
        if (!readExact(tls, header)) {
            return (false, 0, 0, 0, Array<UInt8>())
        }
        let length = (Int64(header[0]) << 16) + (Int64(header[1]) << 8) + Int64(header[2])
        let payload = Array<UInt8>(length, repeat: 0)
        if (length > 0 && !readExact(tls, payload)) {
            return (false, 0, 0, 0, Array<UInt8>())
        }
        let id = ((Int64(header[5]) << 24) + (Int64(header[6]) << 16) + (Int64(header[7]) << 8) + Int64(header[8])) &
            0x7FFFFFFF
        return (true, header[3], header[4], id, payload)
    }

    private func writeFrame(tls: TlsSocket, frameType: UInt8, flags: UInt8, streamId: Int64,
        payload: Array<UInt8>): Unit {
        let length = payload.size
        let frame = Array<UInt8>(9 + length, repeat: 0)
        frame[0] = UInt8((length >> 16) & 0xFF)
        frame[1] = UInt8((length >> 8) & 0xFF)
        frame[2] = UInt8(length & 0xFF)
        frame[3] = frameType
        frame[4] = flags
        let id = streamId & 0x7FFFFFFF
        frame[5] = UInt8((id >> 24) & 0xFF)
        frame[6] = UInt8((id >> 16) & 0xFF)
        frame[7] = UInt8((id >> 8) & 0xFF)
        frame[8] = UInt8(id & 0xFF)
        for (i in 0..length) {
            frame[9 + i] = payload[i]
        }
        tls.write(frame)
    }

    private func appendLiteral(name: String, value: String, into: ArrayList<UInt8>): Unit {
        into.add(0x00)
        appendString(name, into)
        appendString(value, into)
    }

    private func appendString(text: String, into: ArrayList<UInt8>): Unit {
        let bytes = text.toArray()
        if (bytes.size < 127) {
            into.add(UInt8(bytes.size))
        } else {
            into.add(0x7F)
            into.add(UInt8(bytes.size - 127))
        }
        for (b in bytes) {
            into.add(b)
        }
    }
}

@Test
class RstStreamSurfacedTest {
    @TestCase
    func testInFlightStreamResetFailsFast(): Unit {
        let server = ScriptedH2Server(0)
        let port = server.port
        let client = ClientBuilder()
            .tlsConfig(tlsClientConfig())
            .readTimeout(READ_TIMEOUT)
            .build()

        let start = MonoTime.now()
        var message = ""
        var failed = false
        try {
            let response = client.get("https://127.0.0.1:${port}/reset")
            let buffer = Array<UInt8>(1024, repeat: 0)
            while (true) {
                if (response.body.read(buffer) == 0) {
                    break
                }
            }
        } catch (e: Exception) {
            failed = true
            message = e.message
        }
        let elapsed = (MonoTime.now() - start).toMilliseconds()

        @Expect(failed, true)
        // the reset cause reaches the caller instead of a bare "closed" error
        @Expect(message.contains("reset by the peer"), true)
        @Expect(message.contains("error code: 2"), true)
        // and it does not wait out the read timeout
        @Expect(elapsed < 2000, true)

        client.close()
        server.close()
    }
}
