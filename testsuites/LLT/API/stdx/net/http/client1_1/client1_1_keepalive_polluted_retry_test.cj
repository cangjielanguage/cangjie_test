/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// EXEC: %compiler %import-cangjie-stdx  %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC-PIPE-0: %set_stdx_path %run %run_opt %output %run_utest_opt %run_args 2>&1

/*
 * Test description:
 *      A keep-alive connection that the server polluted with bytes past the
 *      response body must be dropped, and an idempotent bodyless request must
 *      be replayed on a fresh connection instead of failing with a parse error.
 * Test API:
 *      public func Client.get(String)
 */

import stdx.net.http.*
import std.net.*
import std.io.*
import std.sync.*
import std.time.*
import std.convert.*

import std.unittest.*

@Test
class KeepAlivePollutedConnTest {
    @TestCase
    func testRequestAfterPollutedConnection(): Unit {
        let listener = TcpServerSocket(bindAt: 0)
        listener.bind()
        let conns = AtomicInt64(0)
        spawn {
            while (true) {
                let accepted = try {
                    listener.accept()
                } catch (e: Exception) {
                    return
                }
                let index = conns.fetchAdd(1)
                spawn {
                    let buf = Array<UInt8>(8192, repeat: 0)
                    var requests = 0
                    try {
                        while (true) {
                            var head = ""
                            while (!head.contains("\r\n\r\n")) {
                                let n = accepted.read(buf)
                                if (n <= 0) {
                                    return
                                }
                                head += String.fromUtf8(buf[0..n])
                            }
                            requests += 1
                            if (index == 0 && requests == 1) {
                                // valid response followed by junk on the same connection
                                accepted.write(
                                    "HTTP/1.1 200 OK\r\nContent-Length: 2\r\n\r\nokGARBAGE-AFTER-BODY".toArray())
                            } else {
                                accepted.write("HTTP/1.1 200 OK\r\nContent-Length: 1\r\n\r\nZ".toArray())
                            }
                        }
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
        let client = ClientBuilder().readTimeout(5 * Duration.second).build()
        let first = client.get("http://127.0.0.1:${port}/a")
        let firstBody = readBody(first)
        @Expect(firstBody, "ok")
        // Must not surface the polluted status line; the connection is dropped
        // and the request replayed on a new one.
        let second = client.get("http://127.0.0.1:${port}/b")
        @Expect(second.status, 200)
        @Expect(readBody(second), "Z")
        client.close()
        listener.close()
    }

    func readBody(response: HttpResponse): String {
        let buffer = Array<UInt8>(1024, repeat: 0)
        var total = 0
        while (true) {
            let n = response.body.read(buffer[total..])
            if (n == 0) {
                break
            }
            total += n
        }
        return String.fromUtf8(buffer[..total])
    }
}
