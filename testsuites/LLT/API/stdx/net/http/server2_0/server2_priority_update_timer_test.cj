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
// EXEC: %compiler %import-cangjie-stdx %cmp_opt %compile_lib_opt asan/asanGC.cj -o asan.%middle
// EXEC: %compiler %import-cangjie-stdx %cmp_opt %compile_lib_opt config/tlsconfig.cj -o tlsconfig.%middle
// EXEC: %compiler %import-cangjie-stdx %cmp_opt %f asan.%middle tlsconfig.%middle -o %output %cmp_utest_opt
// RUN-EXEC-PIPE-0: %set_stdx_path %run %run_opt %output %run_utest_opt %run_args 2>&1

/*
 * Test description:
 * Compatibility regression for PRIORITY_UPDATE handling on unseen streams
 * (RFC 9218). The server creates the stream without starting the read timers:
 * readHeaderTimeout/readTimeout must only run once the real request (HEADERS)
 * arrives. Previously the stream creation on PRIORITY_UPDATE started the read
 * timers, so a request whose HEADERS arrived after readHeaderTimeout was reset
 * by RST_STREAM although earlier versions processed it normally. The MC-6
 * memory bounding for idle PRIORITY_UPDATE streams is provided by the
 * SettingsMaxConcurrentStreams check, which stays in place.
 *
 * Scenario: a raw h2 client sends a PRIORITY_UPDATE frame (frame type 10)
 * prioritizing stream 3, waits 1.5 seconds (longer than the server's 1s
 * readHeaderTimeout) before sending the HEADERS of stream 3, and must still
 * receive the response.
 */

package tests.server2_0

import stdx.net.http.*
import stdx.net.tls.*
import stdx.log.*
import std.net.*
import std.io.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*
import {asan.*, tlsconfig.*}

const PRIORITY_UPDATE_TYPE: UInt8 = 10 // stdx PRIORITY_UPDATE frame type
const HEADERS_DELAY_MS: Int64 = 1500 // longer than the server's readHeaderTimeout

let CLIENT_PREFACE: Array<UInt8> = "PRI * HTTP/2.0\r\n\r\nSM\r\n\r\n".toArray()
let SETTINGS_ACK: Array<UInt8> = [0, 0, 0, 4, 1, 0, 0, 0, 0]

class PriorityTracker {
    let tls: TlsSocket
    var responseSeen = false
    var rstSeen = false

    init(tls: TlsSocket) {
        this.tls = tls
    }

    func readAndTrack(): Unit {
        let head = readExact(tls, 9)
        let len = Int64(head[0]) << 16 | Int64(head[1]) << 8 | Int64(head[2])
        let ftype = head[3]
        let flags = head[4]
        let sid = UInt32(head[5]) << 24 | UInt32(head[6]) << 16 | UInt32(head[7]) << 8 | UInt32(head[8])
        let payload = readExact(tls, len)
        if (ftype == 0x01 && sid == 3) { // response HEADERS on the prioritized stream
            responseSeen = true
        } else if (ftype == 0x03 && sid == 3) { // RST_STREAM on the prioritized stream
            rstSeen = true
        } else if (ftype == 0x04) { // SETTINGS: ack the server's SETTINGS
            if ((flags & 0x01) == 0) {
                tls.write(SETTINGS_ACK)
            }
        } else if (ftype == 0x06) { // PING: reply with ACK + same payload
            if ((flags & 0x01) == 0) {
                let pong = ArrayList<UInt8>()
                appendAll(pong, frameHeader(len, 0x06, 0x01, 0))
                appendAll(pong, payload)
                tls.write(pong.toArray())
            }
        } else if (ftype == 0x07) { // GOAWAY
            throw Exception("server sent GOAWAY")
        }
    }
}

@Test
class TestPriorityUpdateNoReadTimer {
    let server = ServerBuilder()
        .addr("127.0.0.1").port(0)
        .tlsConfig(serverConfig())
        .readHeaderTimeout(Duration.second) // fires on broken builds during the delay
        .build()

    @TestCase
    func testPriorityUpdateThenDelayedHeaders(): Unit {
        startServer()
        let tcp = TcpSocket("127.0.0.1", server.port)
        tcp.readTimeout = Duration.second * 5
        tcp.connect()
        let tls = TlsSocket.client(tcp, clientConfig: clientConfig())
        tls.handshake()
        let tracker = PriorityTracker(tls)

        let authority = "127.0.0.1:${server.port}"
        let out = ArrayList<UInt8>()
        appendAll(out, CLIENT_PREFACE)
        appendAll(out, [0, 0, 0, 4, 0, 0, 0, 0, 0]) // empty SETTINGS
        appendAll(out, priorityUpdateFrame(3, "u=1"))
        tls.write(out.toArray())
        // read the server's SETTINGS and ack it
        tracker.readAndTrack()
        sleep(Duration.millisecond * HEADERS_DELAY_MS)
        // separate buffer: the delayed HEADERS must not re-send the preface
        tls.write(headersFrame(3, authority, "/p"))

        // the delayed request must be processed normally
        try {
            while (!(tracker.responseSeen || tracker.rstSeen)) {
                tracker.readAndTrack()
            }
        } catch (e: Exception) {
            println("[priority-update-test] read loop ended: ${e}")
        }
        println("[priority-update-test] response=${tracker.responseSeen} rst=${tracker.rstSeen}")
        @Assert(tracker.responseSeen)
        @Assert(!tracker.rstSeen)

        tls.close()
        server.close()
        asanGC()
    }

    func startServer(): Unit {
        server.logger.level = LogLevel.DEBUG // TEMP diagnostic
        server.distributor.register("/p", { ctx => ctx.responseBuilder.body("ok") })
        spawn {
            server.serve()
        }
        while (server.port == 0) {
            sleep(Duration.millisecond * 10)
        }
    }
}

// PRIORITY_UPDATE frame: stream 0, payload = prioritized stream id (4 bytes)
// followed by the priority field value
func priorityUpdateFrame(prioritizedId: UInt32, fieldValue: String): Array<UInt8> {
    let value = fieldValue.toArray()
    let len = 4 + value.size
    let out = ArrayList<UInt8>()
    appendAll(out, frameHeader(len, PRIORITY_UPDATE_TYPE, 0, 0))
    out.add(UInt8((prioritizedId >> 24) & 0xFF))
    out.add(UInt8((prioritizedId >> 16) & 0xFF))
    out.add(UInt8((prioritizedId >> 8) & 0xFF))
    out.add(UInt8(prioritizedId & 0xFF))
    appendAll(out, value)
    out.toArray()
}

func appendAll(out: ArrayList<UInt8>, bytes: Array<UInt8>): Unit {
    for (b in bytes) {
        out.add(b)
    }
}

func frameHeader(len: Int64, ftype: UInt8, flags: UInt8, streamId: UInt32): Array<UInt8> {
    [
        UInt8((len >> 16) & 0xFF), UInt8((len >> 8) & 0xFF), UInt8(len & 0xFF),
        ftype, flags,
        UInt8((streamId >> 24) & 0xFF), UInt8((streamId >> 16) & 0xFF),
        UInt8((streamId >> 8) & 0xFF), UInt8(streamId & 0xFF)
    ]
}

// HPACK: literal header field without indexing with a new name
func hpackLiteral(name: String, value: String): Array<UInt8> {
    let out = ArrayList<UInt8>()
    out.add(0x00)
    let nb = name.toArray()
    out.add(UInt8(nb.size))
    appendAll(out, nb)
    let vb = value.toArray()
    out.add(UInt8(vb.size))
    appendAll(out, vb)
    out.toArray()
}

func requestHeadersBlock(authority: String, path: String): Array<UInt8> {
    let out = ArrayList<UInt8>()
    appendAll(out, hpackLiteral(":method", "GET"))
    appendAll(out, hpackLiteral(":scheme", "https"))
    appendAll(out, hpackLiteral(":authority", authority))
    appendAll(out, hpackLiteral(":path", path))
    out.toArray()
}

// HEADERS frame with END_HEADERS | END_STREAM
func headersFrame(streamId: UInt32, authority: String, path: String): Array<UInt8> {
    let block = requestHeadersBlock(authority, path)
    let out = ArrayList<UInt8>()
    appendAll(out, frameHeader(block.size, 0x01, 0x05, streamId))
    appendAll(out, block)
    out.toArray()
}

// read exactly n bytes from the connection
func readExact(conn: TlsSocket, n: Int64): Array<UInt8> {
    let result = ArrayList<UInt8>()
    while (result.size < n) {
        let buf = Array<UInt8>(n - result.size, repeat: 0)
        let r = conn.read(buf)
        if (r <= 0) {
            throw Exception("connection closed while reading ${n} bytes, got ${result.size}")
        }
        for (i in 0..r) {
            result.add(buf[i])
        }
    }
    result.toArray()
}
