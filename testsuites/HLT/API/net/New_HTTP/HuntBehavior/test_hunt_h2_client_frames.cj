/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 2
// DEPENDENCE: ../data
// EXEC: %compiler %import-cangjie-stdx %cmp_opt %link_openssl %f -o %output %cmp_utest_opt
// RUN-EXEC: %run_stdx %output %run_utest_opt --parallel=false

import stdx.net.http.*
import stdx.net.tls.*
import stdx.net.tls.common.*
import stdx.crypto.x509.*
import stdx.crypto.keys.*
import stdx.log.LogLevel
import stdx.logger.SimpleLogger
import std.net.*
import std.io.*
import std.convert.*
import std.fs.*
import std.collection.*
import std.time.*
import std.sync.*
import std.unittest.*

class Counter {
    var responded: Int64 = 0
}

func u8hf(v: Int64): UInt8 { return UInt8(v & 0xFF) }
func iminhf(a: Int64, b: Int64): Int64 { if (a < b) { a } else { b } }

const FT_DATA_HF: UInt8 = 0x0
const FT_HEADERS_HF: UInt8 = 0x1
const FT_RST_STREAM_HF: UInt8 = 0x3
const FT_SETTINGS_HF: UInt8 = 0x4
const FT_PING_HF: UInt8 = 0x6
const FT_GOAWAY_HF: UInt8 = 0x7
const FT_WU_HF: UInt8 = 0x8

func frameBytesHf(ftype: UInt8, flags: UInt8, sid: Int64, payload: Array<UInt8>): Array<UInt8> {
    let out = Array<UInt8>(9 + payload.size, repeat: 0)
    let l = payload.size
    out[0] = u8hf(l >> 16); out[1] = u8hf(l >> 8); out[2] = u8hf(l)
    out[3] = ftype; out[4] = flags
    let id = sid & 0x7FFFFFFF
    out[5] = u8hf(id >> 24); out[6] = u8hf(id >> 16); out[7] = u8hf(id >> 8); out[8] = u8hf(id)
    for (i in 0..payload.size) { out[9 + i] = payload[i] }
    return out
}

func hpackLitHf(name: String, value: String): ArrayList<UInt8> {
    let out = ArrayList<UInt8>()
    out.add(0x00)
    let n = name.toArray(); let v = value.toArray()
    if (n.size < 127) { out.add(u8hf(n.size)) } else { out.add(0x7F); out.add(u8hf(n.size - 127)) }
    for (b in n) { out.add(b) }
    if (v.size < 127) { out.add(u8hf(v.size)) } else { out.add(0x7F); out.add(u8hf(v.size - 127)) }
    for (b in v) { out.add(b) }
    return out
}

func hpackHeadersHf(pairs: Array<(String, String)>): Array<UInt8> {
    let out = ArrayList<UInt8>()
    for ((k, val) in pairs) {
        for (b in hpackLitHf(k, val)) { out.add(b) }
    }
    return out.toArray()
}

func hpackRespHeadersHf(contentLength: String): Array<UInt8> {
    let out = ArrayList<UInt8>()
    out.add(0x88)
    for (b in hpackLitHf("content-length", contentLength)) { out.add(b) }
    return out.toArray()
}

func settingsPayloadHf(entries: Array<(Int64, Int64)>): Array<UInt8> {
    let out = ArrayList<UInt8>()
    for ((id, v) in entries) {
        out.add(u8hf(id >> 8)); out.add(u8hf(id))
        out.add(u8hf(v >> 24)); out.add(u8hf(v >> 16)); out.add(u8hf(v >> 8)); out.add(u8hf(v))
    }
    return out.toArray()
}

func goawayPayloadHf(lastSid: Int64, errorCode!: Int64 = 0): Array<UInt8> {
    let out = Array<UInt8>(8, repeat: 0)
    let id = lastSid & 0x7FFFFFFF
    out[0] = u8hf(id >> 24); out[1] = u8hf(id >> 16); out[2] = u8hf(id >> 8); out[3] = u8hf(id)
    out[4] = u8hf(errorCode >> 24); out[5] = u8hf(errorCode >> 16)
    out[6] = u8hf(errorCode >> 8); out[7] = u8hf(errorCode)
    return out
}

func wuIncHf(pl: Array<UInt8>): Int64 {
    return (Int64(pl[0]) << 24) + (Int64(pl[1]) << 16) + (Int64(pl[2]) << 8) + Int64(pl[3])
}

func intPayloadHf(v: Int64): Array<UInt8> {
    let out = Array<UInt8>(4, repeat: 0)
    out[0] = u8hf(v >> 24); out[1] = u8hf(v >> 16); out[2] = u8hf(v >> 8); out[3] = u8hf(v)
    return out
}

func readExactHf(sock: TlsSocket, buf: Array<UInt8>): Bool {
    var got = 0
    while (got < buf.size) {
        let n = sock.read(buf[got..])
        if (n <= 0) { return false }
        got += n
    }
    return true
}

func h2ReadFrameHf(sock: TlsSocket): (Bool, UInt8, UInt8, Int64, Array<UInt8>) {
    let h = Array<UInt8>(9, repeat: 0)
    if (!readExactHf(sock, h)) { return (false, 0, 0, 0, Array<UInt8>(0, repeat: 0)) }
    let len = (Int64(h[0]) << 16) + (Int64(h[1]) << 8) + Int64(h[2])
    let ftype = h[3]
    let flags = h[4]
    var sid = (Int64(h[5]) << 24) + (Int64(h[6]) << 16) + (Int64(h[7]) << 8) + Int64(h[8])
    sid = sid & 0x7FFFFFFF
    let payload = Array<UInt8>(len, repeat: 0)
    if (len > 0) {
        if (!readExactHf(sock, payload)) { return (false, 0, 0, 0, Array<UInt8>(0, repeat: 0)) }
    }
    return (true, ftype, flags, sid, payload)
}

func pemHf(name: String): String {
    return String.fromUtf8(readToEnd(File("data/${name}", Read)))
}

func bodyStrHf(resp: HttpResponse): String {
    let buffer = ArrayList<UInt8>()
    let chunk = Array<UInt8>(8192, repeat: 0)
    while (true) {
        let n = resp.body.read(chunk)
        if (n == 0) { break }
        for (i in 0..n) { buffer.add(chunk[i]) }
    }
    return String.fromUtf8(buffer.toArray())
}

func bigBodyHf(n: Int64): Array<UInt8> {
    let b = Array<UInt8>(n, repeat: 0)
    var i: Int64 = 0
    while (i < n) { b[i] = u8hf(i % 251); i += 1 }
    return b
}

func clientIntegrityHf(resp: HttpResponse, n: Int64): Bool {
    let buffer = ArrayList<UInt8>()
    let chunk = Array<UInt8>(16384, repeat: 0)
    while (true) {
        let k = resp.body.read(chunk)
        if (k == 0) { break }
        for (i in 0..k) { buffer.add(chunk[i]) }
    }
    let got = buffer.toArray()
    if (got.size != n) { return false }
    var i: Int64 = 0
    while (i < n) {
        if (got[i] != u8hf(i % 251)) { return false }
        i += 1
    }
    return true
}

func respondFlowHf(sock: TlsSocket, sid: Int64, body: Array<UInt8>, swInit: Int64): (Bool, Int64) {
    sock.write(frameBytesHf(FT_HEADERS_HF, 0x4, sid, hpackRespHeadersHf("${body.size}")))
    var sw = swInit
    var cw: Int64 = 65535
    var sent = 0
    var wus: Int64 = 0
    while (sent < body.size) {
        let chunk = iminhf(iminhf(16384, body.size - sent), iminhf(sw, cw))
        if (chunk <= 0) {
            var gotWu = false
            while (true) {
                let (ok, ft, fl, s2, pl) = h2ReadFrameHf(sock)
                if (!ok) { return (false, wus) }
                if (ft == FT_WU_HF) {
                    let inc = wuIncHf(pl)
                    if (s2 == 0) { cw += inc } else { if (s2 == sid) { sw += inc } }
                    wus += 1
                    gotWu = true
                    break
                }
                if (ft == FT_PING_HF && (fl & 0x1) == 0) {
                    sock.write(frameBytesHf(FT_PING_HF, 0x1, 0, pl))
                }
                if (ft == FT_SETTINGS_HF && (fl & 0x1) == 0) {
                    sock.write(frameBytesHf(FT_SETTINGS_HF, 0x1, 0, Array<UInt8>(0, repeat: 0)))
                }
                if (ft == 0x3) {
                    println("[respondFlow] RST received while sending")
                    return (false, wus)
                }
            }
            if (!gotWu) { continue }
        }
        let payload = Array<UInt8>(chunk, repeat: 0)
        var i2 = 0
        while (i2 < chunk) { payload[i2] = body[sent + i2]; i2 += 1 }
        let last = (sent + chunk) >= body.size
        let fl: UInt8 = if (last) { 0x1 } else { 0x0 }
        sock.write(frameBytesHf(FT_DATA_HF, fl, sid, payload))
        sent += chunk
        sw -= chunk
        cw -= chunk
    }
    return (true, wus)
}

func startH2FrameServer(mode: String): (TcpServerSocket, Int64, AtomicBool, AtomicInt64) {
    let reuseFlag = AtomicBool(false)
    let observe = AtomicInt64(0)
    let accepts = AtomicInt64(0)
    let listener = TcpServerSocket(bindAt: 0)
    listener.bind()
    var port: Int64 = 0
    while (port == 0) {
        sleep(Duration.millisecond)
        let t = listener.localAddress.toString()
        match (t.lastIndexOf(":")) {
            case Some(i) => port = Int64.parse(t[i + 1..])
            case None => ()
        }
    }
    spawn {
        while (true) {
            var ts: ?TlsSocket = None<TlsSocket>
            try {
                let tcp = listener.accept()
                var cfg = TlsServerConfig(X509Certificate.decodeFromPem(pemHf("end_rsa.cer")),
                    GeneralPrivateKey.decodeFromPem(pemHf("end_rsa_private_key.pem")))
                cfg.supportedAlpnProtocols = ["h2"]
                let sock = TlsSocket.server(tcp, serverConfig: cfg)
                let hr = sock.handshake()
                let pre = Array<UInt8>(24, repeat: 0)
                if (!readExactHf(sock, pre)) { try { sock.close() } catch (x: Exception) { () }; continue }
                let (ok, t, fl, _, pl) = h2ReadFrameHf(sock)
                if (!ok || t != FT_SETTINGS_HF) { try { sock.close() } catch (x: Exception) { () }; continue }
                sock.write(frameBytesHf(FT_SETTINGS_HF, 0, 0, Array<UInt8>(0, repeat: 0)))
                sock.write(frameBytesHf(FT_SETTINGS_HF, 0x1, 0, Array<UInt8>(0, repeat: 0)))
                ts = Some(sock)
            } catch (e: Exception) { return }
            match (ts) {
                case Some(sock) =>
                    if (accepts.fetchAdd(1) + 1 == 1) {
                        try {
                            var goawaySent = false
                            var rstSent = false
                            var pingSent = false
                            var uploaded: Int64 = 0
                            var connDone = (mode == "rst-drain")
                            if (mode == "rst-drain") {
                                let (okh, _, _, sidH, _) = h2ReadFrameHf(sock)
                                if (okh && sidH != 0) {
                                    sock.write(frameBytesHf(FT_HEADERS_HF, 0x4, sidH, hpackRespHeadersHf("100")))
                                    sock.write(frameBytesHf(FT_DATA_HF, 0x0, sidH, Array<UInt8>(10, repeat: 0x44)))
                                    sock.write(frameBytesHf(0x3, 0, sidH, intPayloadHf(2)))
                                }
                                let b2 = Array<UInt8>(4096, repeat: 0)
                                while (true) {
                                    var n = 0
                                    var err = false
                                    try { n = sock.read(b2) } catch (e: Exception) { err = true }
                                    if (err || n <= 0) { break }
                                }
                            }
                            while (!connDone) {
                                let (ok, ft, fl, sid, pl) = h2ReadFrameHf(sock)
                                if (!ok) { break }
                                if (ft == FT_SETTINGS_HF && (fl & 0x1) == 0) {
                                    sock.write(frameBytesHf(FT_SETTINGS_HF, 0x1, 0, Array<UInt8>(0, repeat: 0)))
                                }
                                if (ft == FT_PING_HF && (fl & 0x1) == 0) {
                                    sock.write(frameBytesHf(FT_PING_HF, 0x1, 0, pl))
                                }
                                if (ft == FT_DATA_HF && mode == "upload") {
                                    uploaded += pl.size
                                    if ((fl & 0x1) != 0) {
                                        let echoText = "echo-${uploaded}"
                                        sock.write(frameBytesHf(FT_HEADERS_HF, 0x4, sid, hpackRespHeadersHf("${echoText.size}")))
                                        sock.write(frameBytesHf(FT_DATA_HF, 0x1, sid, echoText.toArray()))
                                    }
                                }
                                if (ft == FT_HEADERS_HF) {
                                    if (mode == "goaway") {
                                        if (!goawaySent) {
                                            sock.write(frameBytesHf(FT_HEADERS_HF, 0x4, sid, hpackRespHeadersHf("5")))
                                            sock.write(frameBytesHf(FT_DATA_HF, 0x1, sid, Array<UInt8>(5, repeat: 0x42)))
                                            sock.write(frameBytesHf(FT_GOAWAY_HF, 0, 0, goawayPayloadHf(sid)))
                                            goawaySent = true
                                        } else {
                                            reuseFlag.store(true)
                                            sock.write(frameBytesHf(FT_HEADERS_HF, 0x4, sid, hpackRespHeadersHf("5")))
                                            sock.write(frameBytesHf(FT_DATA_HF, 0x1, sid, Array<UInt8>(5, repeat: 0x45)))
                                        }
                                    } else {
                                        if (mode == "ping") {
                                            if (!pingSent) {
                                                let (done, _) = respondFlowHf(sock, sid, Array<UInt8>(5, repeat: 0x41), 65535)
                                                sock.write(frameBytesHf(FT_PING_HF, 0, 0, "abcdefgh".toArray()))
                                                pingSent = true
                                            } else {
                                                sock.write(frameBytesHf(FT_HEADERS_HF, 0x4, sid, hpackRespHeadersHf("5")))
                                                sock.write(frameBytesHf(FT_DATA_HF, 0x1, sid, Array<UInt8>(5, repeat: 0x45)))
                                            }
                                        } else {
                                            if (mode == "flow") {
                                                if (observe.load() == 0) {
                                                    sock.write(frameBytesHf(FT_SETTINGS_HF, 0, 0, settingsPayloadHf([(0x4, 10)])))
                                                    sleep(Duration.millisecond * 100)
                                                    let (done, wus) = respondFlowHf(sock, sid, bigBodyHf(1000), 10)
                                                    observe.store(if (done) { 1000 + wus } else { -1 })
                                                } else {
                                                    sock.write(frameBytesHf(FT_HEADERS_HF, 0x4, sid, hpackRespHeadersHf("5")))
                                                    sock.write(frameBytesHf(FT_DATA_HF, 0x1, sid, Array<UInt8>(5, repeat: 0x45)))
                                                }
                                                } else {
                                                    if (mode == "rst") {
                                                        if (!rstSent) {
                                                            sock.write(frameBytesHf(FT_HEADERS_HF, 0x4, sid, hpackRespHeadersHf("100")))
                                                            sock.write(frameBytesHf(FT_DATA_HF, 0x0, sid, Array<UInt8>(10, repeat: 0x44)))
                                                            sleep(Duration.millisecond * 50)
                                                            sock.write(frameBytesHf(0x3, 0, sid, intPayloadHf(2)))
                                                            rstSent = true
                                                        } else {
                                                            sock.write(frameBytesHf(FT_HEADERS_HF, 0x4, sid, hpackRespHeadersHf("5")))
                                                            sock.write(frameBytesHf(FT_DATA_HF, 0x1, sid, Array<UInt8>(5, repeat: 0x45)))
                                                            observe.store(1)
                                                        }
                                                    } else {
                                                        if (mode == "upload") {
                                                        } else {
                                                            if (mode == "large") {
                                                            if (observe.load() == 0) {
                                                                let (done, wus) = respondFlowHf(sock, sid, bigBodyHf(204800), 65535)
                                                                observe.store(if (done) { 204800 + wus } else { -1 })
                                                            } else {
                                                                sock.write(frameBytesHf(FT_HEADERS_HF, 0x4, sid, hpackRespHeadersHf("5")))
                                                                sock.write(frameBytesHf(FT_DATA_HF, 0x1, sid, Array<UInt8>(5, repeat: 0x45)))
                                                            }
                                                        }
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        } catch (e: Exception) { () }
                        try { sock.close() } catch (x: Exception) { () }
                    } else {
                        try {
                            while (true) {
                                let (ok, ft, fl, sid, pl) = h2ReadFrameHf(sock)
                                if (!ok) { break }
                                if (ft == FT_SETTINGS_HF && (fl & 0x1) == 0) {
                                    sock.write(frameBytesHf(FT_SETTINGS_HF, 0x1, 0, Array<UInt8>(0, repeat: 0)))
                                }
                                if (ft == FT_PING_HF && (fl & 0x1) == 0) {
                                    sock.write(frameBytesHf(FT_PING_HF, 0x1, 0, pl))
                                }
                                if (ft == FT_HEADERS_HF) {
                                    sock.write(frameBytesHf(FT_HEADERS_HF, 0x4, sid, hpackRespHeadersHf("5")))
                                    sock.write(frameBytesHf(FT_DATA_HF, 0x1, sid, Array<UInt8>(5, repeat: 0x45)))
                                }
                            }
                        } catch (e: Exception) { () }
                        try { sock.close() } catch (x: Exception) { () }
                    }
                case None => return
            }
        }
    }
    sleep(Duration.millisecond * 150)
    return (listener, port, reuseFlag, observe)
}

func h2FrameClientBuilder(): ClientBuilder {
    var cfg = TlsClientConfig()
    cfg.verifyMode = TrustAll
    cfg.supportedAlpnProtocols = ["h2"]
    return ClientBuilder().tlsConfig(cfg).readTimeout(6 * Duration.second)
}

func h2FrameClient(): Client {
    h2FrameClientBuilder().build()
}

class GoawayLogSink <: OutputStream {
    let first = SyncCounter(1)
    let second = SyncCounter(1)
    let noError = SyncCounter(1)

    public func write(bytes: Array<Byte>): Unit {
        let line = String.fromUtf8(bytes)
        if (line.contains("received goaway, error code:2,") && first.count != 0) {
            first.dec()
        } else if (line.contains("received goaway, error code:11,") && second.count != 0) {
            second.dec()
        } else if (line.contains("received goaway, error code:0,") && noError.count != 0) {
            noError.dec()
        }
    }
}

func acceptGoawayTestConnection(listener: TcpServerSocket): TlsSocket {
    var cfg = TlsServerConfig(X509Certificate.decodeFromPem(pemHf("end_rsa.cer")),
        GeneralPrivateKey.decodeFromPem(pemHf("end_rsa_private_key.pem")))
    cfg.supportedAlpnProtocols = ["h2"]
    let tcp = listener.accept(timeout: Duration.second * 6)
    try {
        tcp.readTimeout = Duration.second * 6
        tcp.writeTimeout = Duration.second * 6
        let sock = TlsSocket.server(tcp, serverConfig: cfg)
        sock.handshake()
        let preface = Array<UInt8>(24, repeat: 0)
        if (!readExactHf(sock, preface)) {
            throw Exception("Missing HTTP/2 connection preface.")
        }
        let (ok, frameType, _, _, _) = h2ReadFrameHf(sock)
        if (!ok || frameType != FT_SETTINGS_HF) {
            throw Exception("Missing initial HTTP/2 SETTINGS.")
        }
        sock.write(frameBytesHf(FT_SETTINGS_HF, 0, 0, Array<UInt8>()))
        sock.write(frameBytesHf(FT_SETTINGS_HF, 0x1, 0, Array<UInt8>()))
        return sock
    } catch (e: Exception) {
        tcp.close()
        throw e
    }
}

func readGoawayTestHeaders(sock: TlsSocket): Int64 {
    for (_ in 0..32) {
        let (ok, frameType, flags, id, payload) = h2ReadFrameHf(sock)
        if (!ok) {
            break
        }
        if (frameType == FT_HEADERS_HF) {
            return id
        }
        if (frameType == FT_PING_HF && (flags & 0x1) == 0) {
            sock.write(frameBytesHf(FT_PING_HF, 0x1, 0, payload))
        }
    }
    throw Exception("Missing request HEADERS.")
}

func readGoawayTestBody(sock: TlsSocket, id: Int64): String {
    let bytes = ArrayList<UInt8>()
    for (_ in 0..32) {
        let (ok, frameType, flags, streamId, payload) = h2ReadFrameHf(sock)
        if (!ok) {
            break
        }
        if (frameType == FT_DATA_HF && streamId == id) {
            bytes.add(all: payload)
            if ((flags & 0x1) != 0) {
                return String.fromUtf8(bytes.toArray())
            }
        }
    }
    throw Exception("Missing request DATA with END_STREAM.")
}

func serveGoawayReplay(listener: TcpServerSocket, rejectRetry: Bool): (String, String) {
    let first = acceptGoawayTestConnection(listener)
    try {
        let acceptedId = readGoawayTestHeaders(first)
        let acceptedBody = "accepted".toArray()
        first.write(frameBytesHf(FT_HEADERS_HF, 0x4, acceptedId, hpackRespHeadersHf("${acceptedBody.size}")))

        let rejectedId = readGoawayTestHeaders(first)
        if (rejectedId <= acceptedId) {
            throw Exception("The second request must use a higher stream ID on the same connection.")
        }
        // Wait for END_STREAM so the first attempt has already consumed the input.
        let firstBody = readGoawayTestBody(first, rejectedId)
        first.write(frameBytesHf(FT_GOAWAY_HF, 0, 0, goawayPayloadHf(rejectedId)))
        first.write(frameBytesHf(FT_GOAWAY_HF, 0, 0, goawayPayloadHf(acceptedId)))
        first.write(frameBytesHf(FT_DATA_HF, 0x1, acceptedId, acceptedBody))

        // Keep the first connection open so a transport close cannot cause the retry.
        let second = acceptGoawayTestConnection(listener)
        try {
            let retryId = readGoawayTestHeaders(second)
            let retryBody = readGoawayTestBody(second, retryId)
            if (rejectRetry) {
                second.write(frameBytesHf(FT_GOAWAY_HF, 0, 0, goawayPayloadHf(0)))
                try {
                    let unexpected = listener.accept(timeout: Duration.second)
                    unexpected.close()
                    throw Exception("The client attempted a second replay after another GOAWAY.")
                } catch (_: SocketTimeoutException) {
                    ()
                }
            } else {
                let reply = "retried".toArray()
                second.write(frameBytesHf(FT_HEADERS_HF, 0x4, retryId, hpackRespHeadersHf("${reply.size}")))
                second.write(frameBytesHf(FT_DATA_HF, 0x1, retryId, reply))
            }
            return (firstBody, retryBody)
        } finally {
            second.close()
        }
    } finally {
        first.close()
    }
}

func serveDrainingGoawayConnections(listener: TcpServerSocket): Unit {
    let sockets = ArrayList<TlsSocket>()
    let bodies = ["below-limit", "at-limit", "new-connection"]
    try {
        for (i in 0..bodies.size) {
            let socket = acceptGoawayTestConnection(listener)
            sockets.add(socket)
            let id = readGoawayTestHeaders(socket)
            if (id != 1) {
                throw Exception("Expected stream 1 on a new connection, got stream ${id}.")
            }
            socket.write(frameBytesHf(FT_HEADERS_HF, 0x4, id, hpackRespHeadersHf("${bodies[i].size}")))
            if (i == 0) {
                socket.write(frameBytesHf(FT_GOAWAY_HF, 0, 0, goawayPayloadHf(id + 2, errorCode: 0x2)))
            } else if (i == 1) {
                socket.write(frameBytesHf(FT_GOAWAY_HF, 0, 0, goawayPayloadHf(id, errorCode: 0xb)))
            }
        }
        // Wait until both old connections have been replaced before completing either body.
        for (i in 0..bodies.size) {
            sockets[i].write(frameBytesHf(FT_DATA_HF, 0x1, 1, bodies[i].toArray()))
        }
        // Keep the retired peer sockets open until the client closes them.
        for (i in 0..2) {
            waitForGoawayConnectionClose(sockets[i])
        }
    } finally {
        for (socket in sockets) {
            socket.close()
        }
    }
}

func waitForGoawayConnectionClose(socket: TlsSocket): Unit {
    for (_ in 0..32) {
        let (ok, _, _, _, _) = h2ReadFrameHf(socket)
        if (!ok) {
            return
        }
    }
    throw Exception("The client did not close the drained GOAWAY connection.")
}

func serveDisconnectAfterGoaway(listener: TcpServerSocket): Unit {
    let first = acceptGoawayTestConnection(listener)
    try {
        let warmup = readGoawayTestHeaders(first)
        first.write(frameBytesHf(FT_HEADERS_HF, 0x5, warmup, hpackRespHeadersHf("0")))
        let accepted = readGoawayTestHeaders(first)
        if (accepted <= warmup) {
            throw Exception("Expected the second request on the original connection.")
        }
        first.write(frameBytesHf(FT_GOAWAY_HF, 0, 0, goawayPayloadHf(accepted, errorCode: 0x2)))
    } finally {
        first.close()
    }
    // Answer any request on the replacement, so a hidden replay would return 200.
    let second = acceptGoawayTestConnection(listener)
    try {
        let id = readGoawayTestHeaders(second)
        second.write(frameBytesHf(FT_HEADERS_HF, 0x5, id, hpackRespHeadersHf("0")))
    } finally {
        second.close()
    }
}

@Test
class HuntH2GoawayReplay {
    private func checkReplay(rejectRetry: Bool): Unit {
        let loopback = IPv4Address(127, 0, 0, 1)
        let listener = TcpServerSocket(bindAt: IPSocketAddress(loopback, 0))
        listener.bind()
        let client = h2FrameClient()
        try {
            let origin = "https://${listener.localAddress}"
            let server = spawn { serveGoawayReplay(listener, rejectRetry) }
            let accepted = client.get("${origin}/accepted")
            @Expect(accepted.status, 200)

            let expectedBody = "body-consumed-before-goaway"
            let body = ByteBuffer(expectedBody.toArray())
            if (rejectRetry) {
                @AssertThrows[HttpException](client.post("${origin}/upload", body))
            } else {
                let retried = client.post("${origin}/upload", body)
                @Expect(retried.status, 200)
                @Expect(bodyStrHf(retried), "retried")
            }
            @Expect(bodyStrHf(accepted), "accepted")
            let (originalBody, replayedBody) = server.get(Duration.second * 10)
            @Expect(originalBody, expectedBody)
            @Expect(replayedBody, expectedBody)
        } finally {
            try {
                client.close()
            } finally {
                listener.close()
            }
        }
    }

    @TestCase
    func replayExcludedStreamWithoutReplayingAcceptedStream(): Unit {
        checkReplay(false)
    }

    @TestCase
    func stopAfterOneReplayWhenPeerSendsAnotherGoaway(): Unit {
        checkReplay(true)
    }

    @TestCase
    func errorGoawayKeepsAcceptedStreamsOnBothDrainingConnections(): Unit {
        let listener = TcpServerSocket(bindAt: IPSocketAddress(IPv4Address(127, 0, 0, 1), 0))
        listener.bind()
        let warnings = GoawayLogSink()
        let logger = SimpleLogger(warnings)
        logger.level = LogLevel.WARN
        let client = h2FrameClientBuilder().logger(logger).build()
        try {
            let origin = "https://${listener.localAddress}"
            let peer = spawn { serveDrainingGoawayConnections(listener) }
            let first = client.get("${origin}/below-limit")
            warnings.first.waitUntilZero(timeout: Duration.second * 6)
            @Assert(warnings.first.count, 0)
            let second = client.get("${origin}/at-limit")
            warnings.second.waitUntilZero(timeout: Duration.second * 6)
            @Assert(warnings.second.count, 0)
            let third = client.get("${origin}/new-connection")
            @Expect(first.status, 200)
            @Expect(second.status, 200)
            @Expect(third.status, 200)
            @Expect(bodyStrHf(first), "below-limit")
            @Expect(bodyStrHf(second), "at-limit")
            @Expect(bodyStrHf(third), "new-connection")
            peer.get(Duration.second * 6)
        } finally {
            try {
                client.close()
            } finally {
                listener.close()
            }
        }
    }

    @TestCase
    func acceptedRequestIsNotReplayedWhenDrainingPeerDisconnects(): Unit {
        let listener = TcpServerSocket(bindAt: IPSocketAddress(IPv4Address(127, 0, 0, 1), 0))
        listener.bind()
        let client = h2FrameClient()
        try {
            let origin = "https://${listener.localAddress}"
            let peer = spawn { serveDisconnectAfterGoaway(listener) }
            @Assert(client.get("${origin}/warmup").status, 200)
            @AssertThrows[HttpException](client.get("${origin}/accepted"))
            @Expect(client.get("${origin}/new-request").status, 200)
            peer.get(Duration.second * 6)
        } finally {
            try {
                client.close()
            } finally {
                listener.close()
            }
        }
    }
}

class PausedInitialHeadersSocket <: TlsConnection {
    let headersOnWire = AtomicBool(false)
    let finishWrite = SyncCounter(1)

    private var receivedBytes = 0

    PausedInitialHeadersSocket(private let socket: TlsSocket, private let releaseAfterBytes: ?Int64) {}

    public prop handshakeResult: ?TlsHandshakeResult {
        get() { socket.handshakeResult }
    }

    public prop localAddress: SocketAddress {
        get() { socket.localAddress }
    }

    public prop remoteAddress: SocketAddress {
        get() { socket.remoteAddress }
    }

    public mut prop readTimeout: ?Duration {
        get() { socket.readTimeout }
        set(value) { socket.readTimeout = value }
    }

    public mut prop writeTimeout: ?Duration {
        get() { socket.writeTimeout }
        set(value) { socket.writeTimeout = value }
    }

    public func handshake(timeout!: ?Duration): TlsHandshakeResult {
        socket.handshake(timeout: timeout)
    }

    public func read(buffer: Array<UInt8>): Int64 {
        if (let Some(boundary) <- releaseAfterBytes) {
            // The next read after the peer's last frame means that frame has
            // been processed. Release the writer without relying on a sleep.
            if (receivedBytes == boundary && finishWrite.count != 0) {
                finishWrite.dec()
            }
        }
        let n = socket.read(buffer)
        receivedBytes += n
        return n
    }

    public func write(buffer: Array<UInt8>): Unit {
        socket.write(buffer)
        if (buffer.size >= 9 && buffer[3] == FT_HEADERS_HF && (buffer[4] & 0x4) != 0 &&
            buffer[5] == 0 && buffer[6] == 0 && buffer[7] == 0 && buffer[8] == 1) {
            headersOnWire.store(true)
            finishWrite.waitUntilZero(timeout: Duration.second * 6)
        }
    }

    public func close(): Unit {
        socket.close()
    }

    public func isClosed(): Bool {
        socket.isClosed()
    }

    public func toString(): String {
        socket.toString()
    }
}

func pausedH2FrameClient(transport: AtomicOptionReference<PausedInitialHeadersSocket>,
    releaseAfterBytes!: ?Int64 = None): Client {
    var tlsConfig = TlsClientConfig()
    tlsConfig.verifyMode = TrustAll
    tlsConfig.supportedAlpnProtocols = ["h2"]
    let config = tlsConfig
    return ClientBuilder().tlsConfig(config).connector({ address: SocketAddress =>
        let tcp = TcpSocket(address)
        try {
            tcp.connect()
            let socket = TlsSocket.client(tcp, clientConfig: config)
            socket.handshake()
            let wrapped = PausedInitialHeadersSocket(socket, releaseAfterBytes)
            transport.store(Some(wrapped))
            wrapped
        } catch (e: Exception) {
            tcp.close()
            throw e
        }
    }).readTimeout(Duration.second * 6).build()
}

func expectCancelAfterHeaders(sock: TlsSocket, streamId: Int64): Unit {
    for (_ in 0..32) {
        let (ok, frameType, _, id, payload) = h2ReadFrameHf(sock)
        if (!ok) {
            break
        }
        if (id == streamId) {
            if (frameType == 0x3 && payload.size == 4 && wuIncHf(payload) == 0x8) {
                return
            }
            throw Exception("Expected RST_STREAM(CANCEL), got frame type ${frameType} on stream ${id}.")
        }
    }
    throw Exception("Missing RST_STREAM(CANCEL) after the first HEADERS.")
}

@Test
func cancelTimedOutRequestAfterInitialHeadersReachPeer(): Unit {
    let listener = TcpServerSocket(bindAt: IPSocketAddress(IPv4Address(127, 0, 0, 1), 0))
    listener.bind()
    let cancelSeen = SyncCounter(1)
    let transport = AtomicOptionReference<PausedInitialHeadersSocket>(None)
    let client = pausedH2FrameClient(transport)
    try {
        let peer = spawn {
            let socket = acceptGoawayTestConnection(listener)
            try {
                let firstId = readGoawayTestHeaders(socket)
                expectCancelAfterHeaders(socket, firstId)
                cancelSeen.dec()
                let secondId = readGoawayTestHeaders(socket)
                socket.write(frameBytesHf(FT_HEADERS_HF, 0x5, secondId, hpackRespHeadersHf("0")))
                (firstId, secondId)
            } finally {
                socket.close()
            }
        }
        let origin = "https://${listener.localAddress}"
        let request = HttpRequestBuilder().url("${origin}/timeout").version(HTTP2_0).post()
            .body("body").writeTimeout(Duration.second * 2).build()
        try {
            @AssertThrows[HttpTimeoutException](client.send(request))
            @Assert(transport.load().getOrThrow().headersOnWire.load())
        } finally {
            if (let Some(wrapped) <- transport.load()) {
                wrapped.finishWrite.dec()
            }
        }
        cancelSeen.waitUntilZero(timeout: Duration.second * 6)
        @Assert(cancelSeen.count, 0)
        @Expect(client.get("${origin}/next").status, 200)
        let (firstId, secondId) = peer.get(Duration.second * 6)
        @Expect(firstId, 1)
        @Expect(secondId, 3)
    } finally {
        try {
            client.close()
        } finally {
            listener.close()
        }
    }
}

@Test
class HuntH2EarlyPeerReset {
    private func checkEarlyReset(withResponse: Bool): Unit {
        let headers = frameBytesHf(FT_HEADERS_HF, 0x4, 1, hpackRespHeadersHf("8"))
        let data = frameBytesHf(FT_DATA_HF, 0, 1, "part".toArray())
        let reset = frameBytesHf(FT_RST_STREAM_HF, 0, 1, intPayloadHf(0x2))
        let frames = if (withResponse) { [headers, data, reset] } else { [reset] }
        // The peer starts with two empty SETTINGS frames (9 bytes each).
        let peerBytes = 18 + (if (withResponse) { headers.size + data.size } else { 0 }) + reset.size
        let listener = TcpServerSocket(bindAt: IPSocketAddress(IPv4Address(127, 0, 0, 1), 0))
        listener.bind()
        let finished = SyncCounter(1)
        let transport = AtomicOptionReference<PausedInitialHeadersSocket>(None)
        let client = pausedH2FrameClient(transport, releaseAfterBytes: peerBytes)
        let peer = spawn {
            let socket = acceptGoawayTestConnection(listener)
            try {
                let id = readGoawayTestHeaders(socket)
                if (id != 1) {
                    throw Exception("Expected first request on stream 1, got stream ${id}.")
                }
                for (frame in frames) {
                    socket.write(frame)
                }
                finished.waitUntilZero(timeout: Duration.second * 6)
            } finally {
                socket.close()
            }
        }
        try {
            let url = "https://${listener.localAddress}/peer-reset"
            let request = HttpRequestBuilder().url(url).version(HTTP2_0).post().body("request").build()
            if (withResponse) {
                let response = client.send(request)
                @Assert(response.status, 200)
                let prefix = Array<UInt8>(4, repeat: 0)
                @Assert(response.body.read(prefix), 4)
                @Expect(String.fromUtf8(prefix), "part")
                @AssertThrows[HttpException](response.body.read(prefix))
            } else {
                try {
                    _ = client.send(request)
                    @Fail("Expected HttpException for reset before response HEADERS.")
                } catch (e: HttpException) {
                    @Expect(e.message, "Stream closed.")
                }
            }
            let wrapped = transport.load().getOrThrow()
            @Assert(wrapped.headersOnWire.load())
            wrapped.finishWrite.waitUntilZero(timeout: Duration.second * 6)
            @Assert(wrapped.finishWrite.count, 0)
        } finally {
            finished.dec()
            try {
                client.close()
            } finally {
                listener.close()
            }
        }
        peer.get(Duration.second * 6)
    }

    @TestCase
    func keepsQueuedResponseWhenPeerResetsDuringInitialHeadersWrite(): Unit {
        checkEarlyReset(true)
    }

    @TestCase
    func preservesClosedErrorWhenPeerResetsBeforeResponseHeaders(): Unit {
        checkEarlyReset(false)
    }
}

@Test
class HuntH2ClientFrames {
    @TestCase
    func clientMustNotOpenStreamsAfterGoaway(): Unit {
        let (listener, port, reused, _) = startH2FrameServer("goaway")
        let logs = GoawayLogSink()
        let logger = SimpleLogger(logs)
        logger.level = LogLevel.DEBUG
        let client = h2FrameClientBuilder().logger(logger).build()
        try {
            let first = client.get("https://127.0.0.1:${port}/p2a")
            logs.noError.waitUntilZero(timeout: Duration.second * 6)
            @Assert(logs.noError.count, 0)
            let second = client.get("https://127.0.0.1:${port}/p2b")
            @Expect(first.status, 200)
            @Expect(second.status, 200)
            @Expect(reused.load(), false)
        } finally {
            try {
                client.close()
            } finally {
                listener.close()
            }
        }
    }

    @TestCase
    func clientPongOnServerPing(): Unit {
        let (listener, port, _, observe) = startH2FrameServer("ping")
        let c = h2FrameClient()
        let r1 = c.get("https://127.0.0.1:${port}/p1")
        let r2 = c.get("https://127.0.0.1:${port}/p1b")
        let observed = observe.load()
        println("[PING] req1=${r1.status} req2=${r2.status} observed=${observed}")
        @Expect(r1.status, 200)
        @Expect(r2.status, 200)
        c.close()
        listener.close()
    }

    @TestCase
    func flowControlSmallWindowIntegrity(): Unit {
        let (listener, port, _, observe) = startH2FrameServer("flow")
        let c = h2FrameClient()
        let r = c.get("https://127.0.0.1:${port}/p4")
        let okBody = clientIntegrityHf(r, 1000)
        let observed = observe.load()
        println("[FLOW] status=${r.status} integrity=${okBody} serverObserved=${observed}")
        @Expect(r.status, 200)
        @Expect(okBody, true)
        @Expect(observed > 1000, true)
        c.close()
        listener.close()
    }

    @TestCase
    func largeResponseIntegrity200k(): Unit {
        let (listener, port, _, observe) = startH2FrameServer("large")
        let c = h2FrameClient()
        let r = c.get("https://127.0.0.1:${port}/p6")
        let okBody = clientIntegrityHf(r, 204800)
        let observed = observe.load()
        println("[LARGE] status=${r.status} integrity=${okBody} serverObserved=${observed}")
        @Expect(r.status, 200)
        @Expect(okBody, true)
        @Expect(observed > 204800, true)
        c.close()
        listener.close()
    }

    @TestCase
    func rstMidResponseCleanErrorHealthyConn(): Unit {
        let (listener, port, _, observe) = startH2FrameServer("rst")
        let c = h2FrameClient()
        var req1 = "ok"
        try {
            let r = c.get("https://127.0.0.1:${port}/p5")
            req1 = "${r.status}"
        } catch (e: Exception) {
            req1 = "EXC: ${e}"
        }
        let r2 = c.get("https://127.0.0.1:${port}/p5b")
        let reused = observe.load()
        println("[RST] req1=${req1} req2=${r2.status} secondStreamServedOnConn1=${reused}")
        @Expect(r2.status, 200)
        c.close()
        listener.close()
    }

    @TestCase
    func upload10kCompletes(): Unit {
        let (listener, port, _, _) = startH2FrameServer("upload")
        let c = h2FrameClient()
        let bigText = String.fromUtf8(Array<UInt8>(10240, repeat: 0x61))
        var respBody = "?"
        try {
            let r = c.send(HttpRequestBuilder().method("POST")
                .url("https://127.0.0.1:${port}/echo").body(bigText).build())
            respBody = bodyStrHf(r)
        } catch (e: Exception) {
            respBody = "EXC: ${e}"
        }
        println("[UPLOAD] body=[${respBody}]")
        @Expect(respBody, "echo-10240")
        c.close()
        listener.close()
    }
    @TestCase
    func h2TwoHundredStreamsRace(): Unit {
        var cfg = TlsServerConfig(X509Certificate.decodeFromPem(pemHf("end_rsa.cer")),
            GeneralPrivateKey.decodeFromPem(pemHf("end_rsa_private_key.pem")))
        cfg.supportedAlpnProtocols = ["h2"]
        let server = ServerBuilder().addr("127.0.0.1").port(0).tlsConfig(cfg).build()
        server.distributor.register("/", { ctx => ctx.responseBuilder.body("ok") })
        spawn { server.serve() }
        while (server.port == 0) { sleep(Duration.millisecond) }
        let port = Int64(server.port)
        let tcp = TcpSocket("127.0.0.1", UInt16(port))
        tcp.connect()
        var ccfg = TlsClientConfig()
        ccfg.verifyMode = TrustAll
        ccfg.supportedAlpnProtocols = ["h2"]
        let ts = TlsSocket.client(tcp, clientConfig: ccfg)
        let hr = ts.handshake()
        ts.write("PRI * HTTP/2.0\r\n\r\nSM\r\n\r\n".toArray())
        ts.write(frameBytesHf(0x4, 0, 0, Array<UInt8>(0, repeat: 0)))
        let getHdr = hpackHeadersHf([(":method", "GET"), (":scheme", "https"),
            (":path", "/"), (":authority", "127.0.0.1:${port}")])
        var out = ArrayList<UInt8>()
        var s: Int64 = 1
        var i: Int64 = 0
        while (i < 200) {
            for (b in frameBytesHf(0x1, 0x5, s, getHdr)) { out.add(b) }
            s += 2
            i += 1
        }
        ts.write(out.toArray())
        let counter = Counter()
        let done = AtomicBool(false)
        spawn {
            while (!done.load()) {
                let (ok, ft, fl, sid, pl) = h2ReadFrameHf(ts)
                if (!ok) { break }
                if (ft == 0x0 && (fl & 0x1) != 0) { counter.responded += 1 }
            }
        }
        var w: Int64 = 0
        while (counter.responded < 200 && w < 6000) { sleep(Duration.millisecond * 50); w += 50 }
        done.store(true)
        try { ts.close() } catch (e: Exception) { () }
        tcp.close()
        server.close()
        println("[RACE-200] responded=${counter.responded}/200")
        @Expect(counter.responded, 200)
    }

    @TestCase
    func h2DataHugeDeclaredLegalWait(): Unit {
        var cfg = TlsServerConfig(X509Certificate.decodeFromPem(pemHf("end_rsa.cer")),
            GeneralPrivateKey.decodeFromPem(pemHf("end_rsa_private_key.pem")))
        cfg.supportedAlpnProtocols = ["h2"]
        let server = ServerBuilder().addr("127.0.0.1").port(0).tlsConfig(cfg).build()
        server.distributor.register("/", { ctx => ctx.responseBuilder.body("ok") })
        spawn { server.serve() }
        while (server.port == 0) { sleep(Duration.millisecond) }
        let port = Int64(server.port)
        let tcp = TcpSocket("127.0.0.1", UInt16(port))
        tcp.connect()
        var ccfg = TlsClientConfig()
        ccfg.verifyMode = TrustAll
        ccfg.supportedAlpnProtocols = ["h2"]
        let ts = TlsSocket.client(tcp, clientConfig: ccfg)
        let hr = ts.handshake()
        ts.write("PRI * HTTP/2.0\r\n\r\nSM\r\n\r\n".toArray())
        ts.write(frameBytesHf(0x4, 0, 0, Array<UInt8>(0, repeat: 0)))
        let hdr = hpackHeadersHf([(":method", "POST"), (":scheme", "https"),
            (":path", "/p"), (":authority", "127.0.0.1:${port}")])
        ts.write(frameBytesHf(0x1, 0x0, 1, hdr))
        var dataDecl = ArrayList<UInt8>()
        dataDecl.add(0xFF); dataDecl.add(0xFF); dataDecl.add(0xFF)
        dataDecl.add(0x0); dataDecl.add(0x0)
        dataDecl.add(0x00); dataDecl.add(0x00); dataDecl.add(0x00); dataDecl.add(0x01)
        for (i in 0..8) { dataDecl.add(0x41) }
        ts.write(dataDecl.toArray())
        sleep(Duration.millisecond * 2000)
        try { ts.close() } catch (e: Exception) { () }
        tcp.close()
        let c2 = h2FrameClient()
        var r2ok = "?"
        try {
            let r2 = c2.get("https://127.0.0.1:${port}/")
            r2ok = "${r2.status}"
        } catch (e: Exception) {
            r2ok = "EXC: ${e}"
        }
        c2.close()
        server.close()
        println("[HUGE-DECL] fresh-conn GET after abandoned huge DATA: ${r2ok}")
        @Expect(r2ok, "200")
    }
    @TestCase
    func rstStreamSurfacedWhenPeerSilent(): Unit {
        let (listener, port, _, _) = startH2FrameServer("rst-drain")
        let c = h2FrameClient()
        let t0 = DateTime.now()
        var outcome = "ok"
        try {
            let r = c.get("https://127.0.0.1:${port}/rst")
            let buffer = ArrayList<UInt8>()
            let chunk = Array<UInt8>(8192, repeat: 0)
            while (true) {
                let n = r.body.read(chunk)
                if (n <= 0) { break }
                for (k in 0..n) { buffer.add(chunk[k]) }
            }
            outcome = "200 bodyBytes=${buffer.size}"
        } catch (e: Exception) {
            let ms = (DateTime.now() - t0).toMilliseconds()
            outcome = "EXC(${ms}ms): ${e}"
        }
        let ms = (DateTime.now() - t0).toMilliseconds()
        c.close()
        listener.close()
        println("[RST-DRAIN] outcome=${outcome} elapsed=${ms}ms")
        @Expect(ms < 2000, true)
    }
}
