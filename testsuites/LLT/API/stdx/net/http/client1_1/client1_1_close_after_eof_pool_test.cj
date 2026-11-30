/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// DEPENDENCE: ../../../../asan
// EXEC: %compiler %import-cangjie-stdx  %cmp_opt %compile_lib_opt asan/asanGC.cj -o asan.%middle
// EXEC: %compiler %import-cangjie-stdx  %cmp_opt %f asan.%middle -o %output %cmp_utest_opt
// RUN-EXEC-PIPE-0: %set_stdx_path %run %run_opt %output %run_utest_opt %run_args 2>&1 | compare %f
// ASSERT: scan normal_body_ok
// ASSERT: scan chunked_body_ok

/*
 * Test description:
 *      MC-4: when a response body is fully consumed (read to EOF), the H1
 *      connection is returned to the engine idle pool. A subsequent close()
 *      on the response must NOT close that pooled connection. The next
 *      request (non-idempotent POST, which is never transparently retried)
 *      must reuse the pooled connection instead of failing with
 *      "Socket is already closed", the pool must keep serving, and the
 *      Resource view of the body must keep reporting isClosed() == true
 *      after close().
 * Test API:
 *      public func send(request: HttpRequest): HttpResponse
 *      public func close(): Unit (HttpResponse body Resource)
 */

package tests.client1_1

import stdx.net.http.*
import asan.*
import stdx.encoding.url.*
import stdx.log.*
import std.net.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*
import std.sync.*

// request head parsed by the fake server: head text + bytes of body already received
struct Mc4ReqHead {
    Mc4ReqHead(let headStr: String, let bodyGot: Int64) {}
}

@Test
class TestClient1_1CloseAfterEofPool {
    // ---- fixture payload and protocol constants (each value named once) ----
    static let GET_RESP_BODY = "hello"          // served by the fake server for GET
    static let POST_RESP_BODY = "post-ok"       // served by the fake server for POST
    static let REQ_BODY = "abc"                 // request body sent by the client POST

    // terminator of an HTTP request/response head: CRLF CRLF
    static let HEAD_END: Array<Byte> = "\r\n\r\n".toArray()
    // case-insensitive marker of the Content-Length request header
    static let CL_MARKER: Array<Byte> = "content-length:".toArray()

    // one 5-byte chunk ("hello") plus the zero-size terminating chunk
    static let CHUNKED_GET_RESP = "HTTP/1.1 200 OK\r\nTransfer-Encoding: chunked\r\n\r\n5\r\nhello\r\n0\r\n\r\n"

    static let SERVER_BUF: Int64 = 8192         // fake-server read buffer
    static let CLIENT_BUF: Int64 = 256          // client-side read buffer

    static let STARTUP_WAIT = Duration.millisecond * 500  // fake server start-up
    static let SETTLE_WAIT = Duration.second              // between request phases

    // ---- byte classification helpers (keep magic numbers out of logic) ----
    static func isDigit(b: Byte): Bool {
        b >= b'0' && b <= b'9'
    }

    static func isSpace(b: Byte): Bool {
        b == b' ' || b == b'\t'
    }

    static func lower(b: Byte): Byte {
        if (b >= b'A' && b <= b'Z') {
            b + 32
        } else {
            b
        }
    }

    // first index of pattern pat inside acc, -1 when absent
    static func indexOfSeq(acc: ArrayList<Byte>, pat: Array<Byte>): Int64 {
        if (acc.size < pat.size) {
            return -1
        }
        var i: Int64 = 0
        while (i + pat.size <= acc.size) {
            var matched = true
            for (k in 0..pat.size) {
                if (acc[i + k] != pat[k]) {
                    matched = false
                    break
                }
            }
            if (matched) {
                return i
            }
            i += 1
        }
        return -1
    }

    // case-insensitive parse of "Content-Length:" from a request head
    static func contentLengthOf(headStr: String): Int64 {
        let bytes = headStr.toArray()
        let marker = CL_MARKER
        var i: Int64 = 0
        while (i + marker.size <= bytes.size) {
            var matched = true
            for (k in 0..marker.size) {
                if (lower(bytes[i + k]) != marker[k]) {
                    matched = false
                    break
                }
            }
            if (matched) {
                var j = i + marker.size
                while (j < bytes.size && isSpace(bytes[j])) {
                    j += 1
                }
                var v: Int64 = 0
                while (j < bytes.size && isDigit(bytes[j])) {
                    v = v * 10 + Int64(bytes[j] - b'0')
                    j += 1
                }
                return v
            }
            i += 1
        }
        return 0
    }

    // read one request head from the connection
    static func readHead(conn: TcpSocket, buf: Array<Byte>): Mc4ReqHead {
        let acc = ArrayList<Byte>()
        var headEnd: Int64 = -1
        while (headEnd < 0) {
            let n = conn.read(buf)
            if (n <= 0) {
                throw SocketException("peer closed before request head complete")
            }
            for (k in 0..n) {
                acc.add(buf[k])
            }
            headEnd = indexOfSeq(acc, HEAD_END)
        }
        let headStr = String.fromUtf8(acc.toArray())
        return Mc4ReqHead(headStr, acc.size - headEnd - HEAD_END.size)
    }

    // GET response with Content-Length body
    static func clGetResp(): String {
        "HTTP/1.1 200 OK\r\nContent-Length: ${GET_RESP_BODY.size}\r\n\r\n${GET_RESP_BODY}"
    }

    // POST response with Content-Length body
    static func postResp(): String {
        "HTTP/1.1 200 OK\r\nContent-Length: ${POST_RESP_BODY.size}\r\n\r\n${POST_RESP_BODY}"
    }

    // serve exactly two keep-alive requests on one connection:
    // GET (Content-Length or chunked body) then POST; then hold until EOF
    static func serveConn(conn: TcpSocket, chunkedGet: Bool): Unit {
        let buf = Array<Byte>(SERVER_BUF, repeat: 0)
        try {
            let hi1 = readHead(conn, buf)
            if (!hi1.headStr.startsWith("GET")) {
                throw SocketException("expected GET as first request")
            }
            conn.write((if (chunkedGet) {
                CHUNKED_GET_RESP
            } else {
                clGetResp()
            }).toArray())
            let hi2 = readHead(conn, buf)
            if (!hi2.headStr.startsWith("POST")) {
                throw SocketException("expected POST as second request")
            }
            let bodyNeed = contentLengthOf(hi2.headStr)
            var consumed: Int64 = hi2.bodyGot
            while (consumed < bodyNeed) {
                let n = conn.read(buf)
                if (n <= 0) {
                    throw SocketException("peer closed before request body complete")
                }
                consumed += n
            }
            conn.write(postResp().toArray())
            // hold the connection open until the client closes it
            while (true) {
                let n = conn.read(buf)
                if (n <= 0) {
                    break
                }
            }
            conn.close()
        } catch (e: Exception) {
            conn.close()
        }
    }

    static func serveGetThenPost(server: TcpServerSocket, acceptCount: AtomicInt64, chunkedGet: Bool): Unit {
        server.bind()
        try {
            while (true) {
                let conn = server.accept()
                acceptCount.fetchAdd(1)
                serveConn(conn, chunkedGet)
            }
        } catch (e: Exception) {
            // server socket closed by the test
        }
    }

    func runGetThenPost(chunkedGet: Bool): Unit {
        let serverSocket = TcpServerSocket(bindAt: 0)
        let acceptCount = AtomicInt64(0)
        let fut = spawn {
            TestClient1_1CloseAfterEofPool.serveGetThenPost(serverSocket, acceptCount, chunkedGet)
        }
        sleep(STARTUP_WAIT)
        let port = (serverSocket.localAddress as IPSocketAddress)?.port ?? 0
        let client = ClientBuilder().build()
        client.logger.level = LogLevel.DEBUG
        let u = URL.parse("http://127.0.0.1:${port}/a")
        let buf = Array<Byte>(CLIENT_BUF, repeat: 0)

        // GET: consume the body to EOF, then close (documented idiom)
        let get = HttpRequestBuilder().url(u).build()
        let resp1 = client.send(get)
        let body1 = StringBuilder()
        while (true) {
            let n = resp1.body.read(buf)
            if (n == 0) {
                break
            }
            body1.append(String.fromUtf8(buf[..n]))
        }
        resp1.close()
        // MC-4 compat guard: after close(), the Resource view of the body must
        // keep reporting isClosed() == true even though the connection was
        // returned to the idle pool and stays open there.
        if (let Some(bodyRes) <- (resp1.body as Resource)) {
            @Expect(bodyRes.isClosed(), true)
        } else {
            @Expect(true, false)
        }
        @Expect(body1.toString(), TestClient1_1CloseAfterEofPool.GET_RESP_BODY)

        // POST is non-idempotent: no transparent reconnect on failure
        let post = HttpRequestBuilder().url(u).method("POST").body(TestClient1_1CloseAfterEofPool.REQ_BODY).build()
        let resp2 = client.send(post)
        @Expect(resp2.status == 200, true)
        let n2 = resp2.body.read(buf)
        @Expect(String.fromUtf8(buf[..n2]), TestClient1_1CloseAfterEofPool.POST_RESP_BODY)
        resp2.close()

        client.close()
        serverSocket.close()
        fut.get()
        // the same keep-alive connection must have served both requests
        @Expect(acceptCount.load() == 1, true)
        println((if (chunkedGet) {
            "chunked_body_ok"
        } else {
            "normal_body_ok"
        }))
        asanGC()
    }

    // ---- normal (Content-Length) response body ----
    @TestCase
    func normalBodyCloseAfterEofKeepsConnPooled(): Unit {
        runGetThenPost(false)
    }

    // ---- chunked response body ----
    @TestCase
    func chunkedBodyCloseAfterEofKeepsConnPooled(): Unit {
        runGetThenPost(true)
    }
}
