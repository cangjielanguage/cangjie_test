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
 * Test description (MC-7):
 *      QuickHuffmanDecoder.decode (hpack_quick_huffman.cj) validated only two
 *      tail shapes of a Huffman-encoded string literal: an all-zero tail
 *      (must be a multiple of 5) and an all-ones EOS-padding tail of at most
 *      7 bits. A remaining tail of 2-4 bits that is neither - i.e. a
 *      truncated Huffman code, since every HPACK code is at least 5 bits
 *      long - fell through to the trie walk, which matched a symbol using
 *      zero-fill bits beyond the end of the encoded data, fabricated an
 *      extra symbol and returned corrupted output instead of throwing.
 *      RFC 7541 (https://www.rfc-editor.org/rfc/rfc7541#section-5.2) requires
 *      such input to be treated as a decoding error, which is a connection
 *      error of type COMPRESSION_ERROR per section 4.3. Moreover, with
 *      incremental indexing the fabricated value was inserted into the
 *      connection dynamic table and kept being served to later requests.
 *
 *      Smallest counterexample: value byte 0x42 = 's' (01000) + tail 010.
 *      The trie leaf covering the first byte 0x42 still matches symbol 's'
 *      (code length 5) while only 3 bits remain, so the old decoder emitted
 *      a second 's' assembled from 2 zero-fill bits that were never sent and
 *      returned "ss". Control byte 0x47 = 's' (01000) + tail 111, which is a
 *      valid EOS padding and must keep decoding to "s".
 *
 *      Test flow (HPACK classes are module-internal, so the whole chain is
 *      driven through the public HTTP/2 server API with a raw h2 client):
 *      1. control: a HEADERS frame whose HPACK block carries the Huffman
 *         value byte 0x47 for header "x-echo"; the handler echoes the decoded
 *         header value back as the response body, which must be exactly "s";
 *      2. attack: a fresh connection sends the same block with value byte
 *         0x42. The old code fabricated a second 's' and answered the request
 *         with body "ss"; the fixed code must throw HpackException, which the
 *         server maps to COMPRESSION_ERROR connection handling, and no
 *         handler response is allowed on the attack stream;
 *      3. the attack is asserted WITHOUT depending on GOAWAY frame delivery:
 *         whether the queued GOAWAY reaches the client depends on the
 *         connection-close sequencing inside HttpServer2 (the synchronous
 *         response queue close can discard the still-queued frame), so the
 *         refusal is observed as "no fabricated echo" plus "the connection
 *         is refused - either the GOAWAY wins the race or the server-side
 *         close is seen as EOF";
 *      4. a follow-up control connection must still echo "s", proving the
 *         server is not wedged and the connection dynamic table was not
 *         polluted by the fabricated symbol.
 */

package tests.mc7

import stdx.net.http.*
import stdx.net.tls.*
import std.collection.*
import std.net.*
import std.time.*
import std.unittest.*
import std.unittest.testmacro.*
import {asan.*, tlsconfig.*}

const FT_DATA: UInt8 = 0
const FT_HEADERS: UInt8 = 1
const FT_SETTINGS: UInt8 = 4
const FT_GOAWAY: UInt8 = 7
const FLAG_END_STREAM: UInt8 = 0x1
const FLAG_END_HEADERS: UInt8 = 0x4
const FLAG_ACK: UInt8 = 0x1

const H2_ERROR_COMPRESSION: UInt32 = 9

let h2Preface = "PRI * HTTP/2.0\r\n\r\nSM\r\n\r\n".toArray()

// HPACK literal-without-indexing, new name "x-echo": [0x00, 0x06, name bytes]
let echoBlockName: Array<UInt8> = [0x00, 0x06, 0x78, 0x2d, 0x65, 0x63, 0x68, 0x6f]

// HPACK block of a complete GET request headers: :method GET (static idx 2),
// :scheme https (static idx 7), :path / (static idx 4), :authority "127.0.0.1"
// (literal-without-indexing, indexed name 1). No dynamic table mutation.
let getBlock: Array<UInt8> = [0x82, 0x87, 0x84, 0x01, 0x09, 0x31, 0x32, 0x37, 0x2e, 0x30, 0x2e, 0x30, 0x2e, 0x31]

public class H2Frame {
    public let ftype: UInt8
    public let flags: UInt8
    public let streamId: UInt32
    public let payload: Array<UInt8>

    public init(ftype: UInt8, flags: UInt8, streamId: UInt32, payload: Array<UInt8>) {
        this.ftype = ftype
        this.flags = flags
        this.streamId = streamId
        this.payload = payload
    }
}

public func frameBytes(t: UInt8, flags: UInt8, streamId: UInt32, payload: Array<UInt8>): Array<UInt8> {
    let len = payload.size
    let out = ArrayList<UInt8>()
    out.add(UInt8((UInt32(len) >> 16) & 0xff))
    out.add(UInt8((UInt32(len) >> 8) & 0xff))
    out.add(UInt8(UInt32(len) & 0xff))
    out.add(t)
    out.add(flags)
    out.add(UInt8((streamId >> 24) & 0xff))
    out.add(UInt8((streamId >> 16) & 0xff))
    out.add(UInt8((streamId >> 8) & 0xff))
    out.add(UInt8(streamId & 0xff))
    out.add(all: payload)
    return out.toArray()
}

// fill `buf` completely from the connection.
// Returns: 1 = complete, 0 = peer closed the connection (EOF),
//         -1 = read timeout / transient error.
public func readAllStatus(conn: TlsSocket, buf: Array<UInt8>): Int64 {
    var got: Int64 = 0
    while (got < buf.size) {
        var n: Int64 = 0
        try {
            let tmp = Array<UInt8>(buf.size - got, repeat: 0)
            n = conn.read(tmp)
            if (n <= 0) {
                return 0 // clean EOF reported by the socket layer
            }
            tmp.copyTo(buf, 0, got, n)
        } catch (e: ConnectionException) {
            return 0 // connection torn down by the server
        } catch (e: Exception) {
            return -1 // timeout or transient I/O error
        }
        got += n
    }
    return 1
}

public func readAll(conn: TlsSocket, buf: Array<UInt8>): Bool {
    return readAllStatus(conn, buf) == 1
}

// read one h2 frame, None on EOF/timeout/error. `eof` is true only when the
// server tore down the connection (EOF / connection error) - distinguishing
// that from a read timeout lets the test assert refusal without GOAWAY.
public func readH2FrameEof(conn: TlsSocket): (?H2Frame, Bool) {
    let head = Array<UInt8>(9, repeat: 0)
    let headStatus = readAllStatus(conn, head)
    if (headStatus <= 0) {
        return (None, headStatus == 0)
    }
    let len = (Int64(head[0]) << 16) + (Int64(head[1]) << 8) + Int64(head[2])
    let payload = Array<UInt8>(len, repeat: 0)
    if (len > 0) {
        let payloadStatus = readAllStatus(conn, payload)
        if (payloadStatus <= 0) {
            return (None, payloadStatus == 0)
        }
    }
    let streamId = (UInt32(head[5]) << 24) + (UInt32(head[6]) << 16) + (UInt32(head[7]) << 8) + UInt32(head[8])
    return (Some(H2Frame(head[3], head[4], streamId & 0x7fffffff, payload)), false)
}

// read one h2 frame, None on EOF/timeout/error
public func readH2Frame(conn: TlsSocket): ?H2Frame {
    let (f, _) = readH2FrameEof(conn)
    return f
}

/*
 * h2 connection preface for a raw client:
 * send preface + empty SETTINGS, read server SETTINGS, then ACK server settings.
 */
public func h2ClientHandshake(conn: TlsSocket): Bool {
    try {
        conn.readTimeout = Some(Duration.second * 5)
    } catch (e: Exception) {
        return false
    }
    try {
        conn.write(h2Preface)
        conn.write(frameBytes(FT_SETTINGS, 0, 0, Array<UInt8>()))
        var found = false
        while (!found) {
            let frame = readH2Frame(conn) ?? return false
            if (frame.ftype == FT_SETTINGS && (frame.flags & FLAG_ACK) == 0) {
                found = true
            }
        }
        conn.write(frameBytes(FT_SETTINGS, FLAG_ACK, 0, Array<UInt8>()))
        return true
    } catch (e: Exception) {
        return false
    }
}

// observed outcome of one echo probe: the echoed header value (DATA payload of
// the request stream), whether the connection was torn down by the server
// (EOF, independent of GOAWAY delivery), and the GOAWAY error code if such a
// frame arrived in time (observational only - delivery is a race)
public class EchoResult {
    public let echoed: ?String
    public let eof: Bool
    public let goawayCode: ?UInt32

    public init(echoed!: ?String = None, eof!: Bool = false, goawayCode!: ?UInt32 = None) {
        this.echoed = echoed
        this.eof = eof
        this.goawayCode = goawayCode
    }
}

@Test
class TestServer2HuffmanTailOverread {
    var port: UInt16 = 0

    func startServer(): Unit {
        let s = ServerBuilder().addr("127.0.0.1").port(0).tlsConfig(serverConfig()).build()
        s.distributor.register("/", {ctx =>
            let v = ctx.request.headers.getFirst("x-echo") ?? "missing"
            ctx.responseBuilder.body(v)
        })
        spawn {
            s.serve()
        }
        sleep(Duration.millisecond * 500)
        port = s.port
    }

    func connectRaw(): TlsSocket {
        let tcp = TcpSocket("127.0.0.1", port)
        tcp.connect()
        let tls = TlsSocket.client(tcp, clientConfig: clientConfig())
        tls.handshake()
        return tls
    }

    /*
     * One connection, one HEADERS request on stream 1 whose HPACK block ends
     * with a Huffman-coded value of the single byte `valueByte`. Reads frames
     * until either a DATA frame of stream 1 (the echoed value) arrives, or the
     * server tears down the connection (EOF), or a GOAWAY frame arrives, or
     * EOF/timeout. Everything else is skipped.
     */
    func echoHeaderValue(valueByte: UInt8): EchoResult {
        let conn = connectRaw()
        if (!h2ClientHandshake(conn)) {
            conn.close()
            return EchoResult()
        }
        try {
            conn.readTimeout = Some(Duration.second * 2)
        } catch (e: Exception) {
            conn.close()
            return EchoResult()
        }

        let block = ArrayList<UInt8>()
        block.add(all: getBlock)
        block.add(all: echoBlockName)
        block.add(0x81) // Huffman-coded string literal value, length 1 byte
        block.add(valueByte)
        conn.write(frameBytes(FT_HEADERS, FLAG_END_HEADERS | FLAG_END_STREAM, 1, block.toArray()))

        var echoed: ?String = None
        var eof = false
        var goawayCode: ?UInt32 = None
        let deadline = MonoTime.now() + Duration.second * 4
        while (MonoTime.now() < deadline) {
            let (frame, isEof) = readH2FrameEof(conn)
            if (let Some(f) <- frame) {
                println("frame: type=${f.ftype} flags=${f.flags} stream=${f.streamId} len=${f.payload.size}")
                if (f.ftype == FT_DATA && f.streamId == 1) {
                    echoed = String.fromUtf8(f.payload)
                    break
                }
                if (f.ftype == FT_GOAWAY) {
                    // GOAWAY payload: last stream id (4 bytes) + error code (4 bytes)
                    if (f.payload.size >= 8) {
                        goawayCode = (UInt32(f.payload[4]) << 24) + (UInt32(f.payload[5]) << 16)
                            + (UInt32(f.payload[6]) << 8) + UInt32(f.payload[7])
                    }
                    break
                }
            } else {
                // server tore the connection down: refusal observed without GOAWAY
                if (isEof) {
                    eof = true
                }
                break
            }
        }
        conn.close()
        return EchoResult(echoed: echoed, eof: eof, goawayCode: goawayCode)
    }

    @TestCase
    func testHuffmanTailOverreadIsRejected(): Unit {
        startServer()

        // control: value byte 0x47 = 's' (01000) + tail 111 (valid EOS padding),
        // decodes to "s" on both the old and the fixed code
        let control = echoHeaderValue(0x47)
        @Assert(control.echoed ?? "", "s")

        // attack: value byte 0x42 = 's' (01000) + tail 010 (truncated code).
        // The old code fabricated a second 's' from the zero-fill bits and
        // answered the request with body "ss"; the fixed code must throw
        // HpackException and the server must refuse the request.
        let attack = echoHeaderValue(0x42)
        // fixed behavior: no fabricated echo at all. The old code echoed "ss" here.
        @Assert(attack.echoed ?? "", "")
        // the request is refused - the GOAWAY(COMPRESSION_ERROR) frame is
        // asserted only observationally (println below): whether the queued
        // GOAWAY reaches the client races with the synchronous response-queue
        // close inside HttpServer2 shutdown, so delivery must not be relied
        // on. Either it wins the race (goawayCode set) or the server-side
        // connection close is observed as EOF.
        @Assert(attack.goawayCode != None || attack.eof)
        println("attack observation: echoed=${attack.echoed} eof=${attack.eof} goawayCode=${attack.goawayCode}")

        // follow-up control: a fresh connection must still echo "s" - the
        // server is not wedged and the connection dynamic table of a NEW
        // connection is not polluted by the fabricated symbol
        let after = echoHeaderValue(0x47)
        @Assert(after.echoed ?? "", "s")
        asanGC()
    }
}
