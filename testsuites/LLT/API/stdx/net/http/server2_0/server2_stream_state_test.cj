/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// DEPENDENCE: ../../tls/files
// DEPENDENCE: ../../../../asan
// DEPENDENCE: ../config
// EXEC: %compiler %import-cangjie-stdx  %cmp_opt %compile_lib_opt asan/asanGC.cj -o asan.%middle
// EXEC: %compiler %import-cangjie-stdx  %cmp_opt %compile_lib_opt config/tlsconfig.cj -o tlsconfig.%middle
// EXEC: %compiler %import-cangjie-stdx  %cmp_opt %f asan.%middle tlsconfig.%middle -o %output %cmp_utest_opt
// RUN-EXEC-PIPE-0: %set_stdx_path %run %run_opt %output %run_utest_opt %run_args 2>&1

/*
 * Test description:
 *      h2 server stream state machine closure (RFC 9113 5.1 / 5.1.1 / 5.4.1):
 *      1. frames (HEADERS/DATA) received on a closed stream must be rejected with a
 *         stream error RST_STREAM(STREAM_CLOSED = 5), instead of being silently ignored;
 *      2. a decreasing (never created) stream id must terminate the connection with
 *         GOAWAY(PROTOCOL_ERROR);
 *      3. the GOAWAY frame on connection errors must be delivered reliably;
 *      4. normal requests are not affected.
 * Test API:
 *      class Server, TlsSocket (raw h2 frames)
 */

import std.net.*
import std.io.*
import std.convert.*
import std.collection.*
import std.time.*
import std.sync.*
import std.unittest.*
import std.unittest.testmacro.*
import stdx.net.http.*
import stdx.net.tls.*
import stdx.net.tls.common.*
import stdx.crypto.x509.*
import stdx.crypto.keys.*
import {asan.*, tlsconfig.*}

const STREAM_CLOSED_CODE: Int64 = 5

func u8(v: Int64): UInt8 { return UInt8(v & 0xFF) }

func h2Frame(ftype: UInt8, flags: UInt8, sid: Int64, payload: Array<UInt8>): Array<UInt8> {
    let out = Array<UInt8>(9 + payload.size, repeat: 0)
    let l = payload.size
    out[0] = u8(l >> 16); out[1] = u8(l >> 8); out[2] = u8(l)
    out[3] = ftype; out[4] = flags
    let id = sid & 0x7FFFFFFF
    out[5] = u8(id >> 24); out[6] = u8(id >> 16); out[7] = u8(id >> 8); out[8] = u8(id)
    for (i in 0..payload.size) { out[9 + i] = payload[i] }
    return out
}

// HPACK literal (never-indexed) request pseudo headers
func hpackReq(port: UInt16, path: String): Array<UInt8> {
    let out = ArrayList<UInt8>()
    let pairs = [(":method", "GET"), (":scheme", "https"),
        (":path", path), (":authority", "127.0.0.1:${port}")]
    for ((k, v) in pairs) {
        out.add(0x00)
        let n = k.toArray(); let vb = v.toArray()
        out.add(u8(n.size))
        for (b in n) { out.add(b) }
        out.add(u8(vb.size))
        for (b in vb) { out.add(b) }
    }
    return out.toArray()
}

func readExact(sock: TlsSocket, buf: Array<UInt8>): Bool {
    var got = 0
    while (got < buf.size) {
        let n = sock.read(buf[got..])
        if (n <= 0) { return false }
        got += n
    }
    return true
}

// returns (ok, frameType, flags, streamId, payload)
func readFrame(sock: TlsSocket): (Bool, UInt8, UInt8, Int64, Array<UInt8>) {
    let h = Array<UInt8>(9, repeat: 0)
    if (!readExact(sock, h)) { return (false, 0, 0, 0, Array<UInt8>(0, repeat: 0)) }
    let len = (Int64(h[0]) << 16) + (Int64(h[1]) << 8) + Int64(h[2])
    var sid = (Int64(h[5]) << 24) + (Int64(h[6]) << 16) + (Int64(h[7]) << 8) + Int64(h[8])
    sid = sid & 0x7FFFFFFF
    let payload = Array<UInt8>(len, repeat: 0)
    if (len > 0 && !readExact(sock, payload)) {
        return (false, 0, 0, 0, Array<UInt8>(0, repeat: 0))
    }
    return (true, h[3], h[4], sid, payload)
}

// read one frame, ack SETTINGS and answer PING automatically
func nextFrame(ts: TlsSocket): (Bool, UInt8, UInt8, Int64, Array<UInt8>) {
    var fr = (false, 0u8, 0u8, 0, Array<UInt8>(0, repeat: 0))
    try {
        fr = readFrame(ts)
    } catch (e: Exception) {
        return (false, 0, 0, 0, Array<UInt8>(0, repeat: 0))
    }
    let (ok, t, fl, sid, pl) = fr
    if (ok) {
        if (t == 0x4 && (fl & 0x1) == 0) {
            ts.write(h2Frame(0x4, 0x1, 0, Array<UInt8>(0, repeat: 0)))
        }
        if (t == 0x6 && (fl & 0x1) == 0) {
            ts.write(h2Frame(0x6, 0x1, 0, pl))
        }
    }
    return fr
}

// h2 client: connect, handshake with ALPN "h2", exchange preface and settings
func h2Connect(port: UInt16): TlsSocket {
    let tcp = TcpSocket("127.0.0.1", port)
    tcp.connect()
    var ccfg = TlsClientConfig()
    ccfg.verifyMode = TrustAll
    ccfg.supportedAlpnProtocols = ["h2"]
    let ts = TlsSocket.client(tcp, clientConfig: ccfg)
    ts.handshake()
    ts.readTimeout = Duration.second * 5
    ts.write("PRI * HTTP/2.0\r\n\r\nSM\r\n\r\n".toArray())
    ts.write(h2Frame(0x4, 0, 0, Array<UInt8>(0, repeat: 0)))
    var g = 0
    while (g < 10) {
        g += 1
        let (ok, t, _, _, _) = nextFrame(ts)
        if (!ok || t == 0x4) { break }
    }
    return ts
}

// send a GET on streamId and wait for the response DATA frame with END_STREAM
func getAndWaitResponse(ts: TlsSocket, port: UInt16, path: String, streamId!: Int64 = 1): Bool {
    ts.write(h2Frame(0x1, 0x5, streamId, hpackReq(port, path)))
    var gotResp = false
    var g = 0
    while (!gotResp && g < 20) {
        g += 1
        let (ok, t, fl, _, _) = nextFrame(ts)
        if (!ok) { break }
        if (t == 0x0 && (fl & 0x1) != 0) { gotResp = true }
    }
    return gotResp
}

// send a HEADERS frame without END_HEADERS followed by CONTINUATION frames
func sendOpenFieldBlock(ts: TlsSocket, port: UInt16, path: String, streamId: Int64,
    continuationCount: Int64, contPayload: Array<UInt8>): Unit {
    ts.write(h2Frame(0x1, 0x0, streamId, hpackReq(port, path)))
    for (_ in 0..continuationCount) {
        ts.write(h2Frame(0x9, 0x0, streamId, contPayload))
    }
}

// observe what the server does after a violation, until RST_STREAM/GOAWAY is seen,
// the connection is closed, or a 5s quiet timeout expires (violation ignored)
// returns (classification, rstCode, sawGoaway, closed)
func observeViolation(ts: TlsSocket): (String, Int64, Bool, Bool) {
    let rstCode = AtomicInt64(-1)
    var sawRst = false
    var sawGoaway = false
    var closed = false
    var g = 0
    while (g < 25) {
        g += 1
        var alive = false
        var dead = false
        var fr = (false, 0u8, 0u8, 0, Array<UInt8>(0, repeat: 0))
        try {
            fr = readFrame(ts)
        } catch (e: Exception) {
            if (e.message.contains("timeout")) {
                alive = true
            } else {
                dead = true
            }
        }
        if (alive) { break }
        if (dead) { closed = true; break }
        let (ok, t, fl, _, pl) = fr
        if (!ok) { closed = true; break }
        if (t == 0x4 && (fl & 0x1) == 0) {
            ts.write(h2Frame(0x4, 0x1, 0, Array<UInt8>(0, repeat: 0)))
        }
        if (t == 0x6 && (fl & 0x1) == 0) {
            ts.write(h2Frame(0x6, 0x1, 0, pl))
        }
        if (t == 0x3 && pl.size == 4) {
            sawRst = true
            rstCode.store((Int64(pl[0]) << 24) + (Int64(pl[1]) << 16) +
                (Int64(pl[2]) << 8) + Int64(pl[3]))
            break
        }
        if (t == 0x7) { sawGoaway = true; break }
    }
    let cls = if (sawRst) {
        "RST"
    } else if (sawGoaway) {
        "GOAWAY"
    } else if (closed) {
        "CLOSED"
    } else {
        "STILL-OPEN"
    }
    return (cls, rstCode.load(), sawGoaway, closed)
}

func startServer(maxStreams!: UInt32 = 100u32): Server {
    let s = ServerBuilder().addr("127.0.0.1").port(0)
        .tlsConfig(serverConfig()).maxConcurrentStreams(maxStreams).build()
    s.distributor.register("/", { ctx => ctx.responseBuilder.body("ok") })
    spawn { s.serve() }
    while (s.port == 0) { sleep(Duration.millisecond) }
    return s
}

func closeQuietly(ts: TlsSocket): Unit {
    try { ts.close() } catch (e: Exception) { () }
}

@Test
class Server2StreamStateTest {
    // HEADERS on a closed stream must be rejected with RST_STREAM(STREAM_CLOSED)
    @TestCase
    func testHeadersOnClosedStream(): Unit {
        let server = startServer()
        let ts = h2Connect(server.port)
        @Expect(getAndWaitResponse(ts, server.port, "/"), true)
        ts.write(h2Frame(0x1, 0x5, 1, hpackReq(server.port, "/again")))
        let (cls, code, sawGoaway, closed) = observeViolation(ts)
        println("HEADERS on closed stream => ${cls}, rstCode=${code}, goaway=${sawGoaway}, closed=${closed}")
        closeQuietly(ts)
        server.close()
        @Expect(cls == "RST", true)
        @Expect(code, STREAM_CLOSED_CODE)
    }

    // DATA on a closed stream (after END_STREAM) must be rejected with RST_STREAM(STREAM_CLOSED)
    @TestCase
    func testDataOnClosedStream(): Unit {
        let server = startServer()
        let ts = h2Connect(server.port)
        @Expect(getAndWaitResponse(ts, server.port, "/"), true)
        ts.write(h2Frame(0x0, 0x1, 1, Array<UInt8>(4, repeat: 0x42)))
        let (cls, code, sawGoaway, closed) = observeViolation(ts)
        println("DATA on closed stream => ${cls}, rstCode=${code}, goaway=${sawGoaway}, closed=${closed}")
        closeQuietly(ts)
        server.close()
        @Expect(cls == "RST", true)
        @Expect(code, STREAM_CLOSED_CODE)
    }

    // HEADERS after RST_STREAM (use after reset) must be rejected with RST_STREAM(STREAM_CLOSED)
    @TestCase
    func testHeadersAfterRst(): Unit {
        let server = startServer()
        let ts = h2Connect(server.port)
        @Expect(getAndWaitResponse(ts, server.port, "/"), true)
        ts.write(h2Frame(0x3, 0, 1, Array<UInt8>(4, repeat: 0x08)))
        ts.write(h2Frame(0x1, 0x5, 1, hpackReq(server.port, "/again")))
        let (cls, code, sawGoaway, closed) = observeViolation(ts)
        println("HEADERS after RST => ${cls}, rstCode=${code}, goaway=${sawGoaway}, closed=${closed}")
        closeQuietly(ts)
        server.close()
        @Expect(cls == "RST", true)
        @Expect(code, STREAM_CLOSED_CODE)
    }

    // a decreasing (never created) stream id must terminate the connection (GOAWAY or close)
    @TestCase
    func testDecreasingStreamId(): Unit {
        let server = startServer()
        let ts = h2Connect(server.port)
        @Expect(getAndWaitResponse(ts, server.port, "/", streamId: 3), true)
        ts.write(h2Frame(0x1, 0x5, 1, hpackReq(server.port, "/back")))
        let (cls, code, sawGoaway, closed) = observeViolation(ts)
        println("decreasing stream id => ${cls}, rstCode=${code}, goaway=${sawGoaway}, closed=${closed}")
        closeQuietly(ts)
        server.close()
        @Expect(cls != "STILL-OPEN", true)
        @Expect(cls != "RST", true)
    }

    // streams beyond maxConcurrentStreams must be refused with RST(REFUSED_STREAM=7);
    // deterministic: occupy all 3 slots with slow handlers, then the 4th stream is refused
    @TestCase
    func testOverLimitStreamRefused(): Unit {
        let server = ServerBuilder().addr("127.0.0.1").port(0)
            .tlsConfig(serverConfig()).maxConcurrentStreams(3).build()
        server.distributor.register("/burst", { ctx =>
            sleep(Duration.millisecond * 500)
            ctx.responseBuilder.body("ok")
        })
        spawn { server.serve() }
        while (server.port == 0) { sleep(Duration.millisecond) }
        let ts = h2Connect(server.port)
        for (sid in [1, 3, 5]) {
            ts.write(h2Frame(0x1, 0x5, sid, hpackReq(server.port, "/burst")))
        }
        sleep(Duration.millisecond * 200) // ensure streams 1/3/5 are created (slots occupied)
        ts.write(h2Frame(0x1, 0x5, 7, hpackReq(server.port, "/burst")))
        let (cls, code, sawGoaway, closed) = observeViolation(ts)
        println("4th stream vs limit=3 => ${cls}, rstCode=${code}, goaway=${sawGoaway}, closed=${closed}")
        closeQuietly(ts)
        server.close()
        @Expect(cls == "RST", true)
        @Expect(code, 7)
    }

    // a CONTINUATION sequence interrupted by a non-CONTINUATION frame must terminate
    // the connection (RFC 9113 4.3: CONTINUATION MUST immediately follow HEADERS)
    @TestCase
    func testContinuationInterrupted(): Unit {
        let server = startServer()
        let ts = h2Connect(server.port)
        sendOpenFieldBlock(ts, server.port, "/", 1, 0, Array<UInt8>(0, repeat: 0))
        ts.write(h2Frame(0x0, 0x1, 1, Array<UInt8>(4, repeat: 0x42))) // DATA interrupts the block
        let (cls, code, sawGoaway, closed) = observeViolation(ts)
        println("continuation interrupted => ${cls}, rstCode=${code}, goaway=${sawGoaway}, closed=${closed}")
        closeQuietly(ts)
        server.close()
        @Expect(cls != "STILL-OPEN", true)
    }

    // the fields block limits must terminate the connection when exceeded:
    // 130 tiny CONTINUATION frames exceed the frame count limit (128)
    @TestCase
    func testContinuationFrameCountBounded(): Unit {
        let server = startServer()
        let ts = h2Connect(server.port)
        sendOpenFieldBlock(ts, server.port, "/", 1, 130, Array<UInt8>(8, repeat: 0x00))
        let (cls, code, sawGoaway, closed) = observeViolation(ts)
        println("continuation frame count => ${cls}, rstCode=${code}, goaway=${sawGoaway}, closed=${closed}")
        closeQuietly(ts)
        server.close()
        @Expect(cls != "STILL-OPEN", true)
    }

    // after more than 1024 closed streams on one connection, a WINDOW_UPDATE on the
    // evicted oldest closed stream must be ignored (connection stays alive) and a
    // fresh stream must still work: control frames on closed streams must not kill
    // long-lived connections
    @TestCase
    func testEvictedStreamControlFrameIgnored(): Unit {
        // a high concurrent-streams limit: all 1025 streams must be created (none
        // refused), otherwise the response collection below would never complete
        let server = startServer(maxStreams: 3000)
        let ts = h2Connect(server.port)
        let streamCount = 1025
        var sid = 1
        for (_ in 0..streamCount) {
            ts.write(h2Frame(0x1, 0x5, sid, hpackReq(server.port, "/")))
            sid += 2
        }
        var doneCount = 0
        var g = 0
        while (doneCount < streamCount && g < streamCount * 6) {
            g += 1
            let (ok, t, fl, _, _) = nextFrame(ts)
            if (!ok) { break }
            if (t == 0x0 && (fl & 0x1) != 0) { doneCount += 1 }
        }
        // WINDOW_UPDATE(increment=1) on the evicted stream 1: must be ignored
        ts.write(h2Frame(0x8, 0, 1, [0u8, 0u8, 0u8, 1u8]))
        sleep(Duration.millisecond * 300)
        var violated = false
        var r = 0
        while (r < 5) {
            r += 1
            var alive = false
            var fr = (false, 0u8, 0u8, 0, Array<UInt8>(0, repeat: 0))
            try { fr = readFrame(ts) } catch (e: Exception) {
                if (!e.message.contains("timeout")) { violated = true }
                alive = true
            }
            if (alive) { break }
            let (ok, t, _, _, _) = fr
            if (!ok) { violated = true; break }
            if (t == 0x3 || t == 0x7) { violated = true; break }
        }
        // a fresh stream on the same connection must still work
        let freshOk = getAndWaitResponse(ts, server.port, "/fresh", streamId: sid)
        println("evicted stream: done=${doneCount}/${streamCount}, wuViolated=${violated}, fresh=${freshOk}")
        closeQuietly(ts)
        server.close()
        @Expect(doneCount, streamCount)
        @Expect(violated, false)
        @Expect(freshOk, true)
    }

    // normal requests on a fresh connection still work after the violation handling
    @TestCase
    func testNormalRequestStillWorks(): Unit {
        let server = startServer()
        let ts = h2Connect(server.port)
        @Expect(getAndWaitResponse(ts, server.port, "/"), true)
        @Expect(getAndWaitResponse(ts, server.port, "/again", streamId: 3), true)
        @Expect(getAndWaitResponse(ts, server.port, "/third", streamId: 5), true)
        closeQuietly(ts)
        server.close()
    }
}
