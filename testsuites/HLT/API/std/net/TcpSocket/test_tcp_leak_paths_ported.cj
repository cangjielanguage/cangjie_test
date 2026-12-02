/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 2
// EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args

import std.net.*
import std.sync.*
import std.time.*

func saPort(sa: SocketAddress): UInt16 {
    return (sa as IPSocketAddress).getOrThrow().port
}

@Test
public class Test_TcpLeakPathsPorted {

    @TestCase
    func case_resolve_loop_canary(): Unit {
        let _ = IPAddress.resolve("localhost")
        var slow = Duration.Zero
        for (i in 0..100) {
            let s = DateTime.now()
            let r = IPAddress.resolve("localhost")
            let el = DateTime.now() - s
            if (el > slow) {
                slow = el
            }
            @Expect(r.size > 0)
        }
        @Expect(IPAddress.resolve("does-not-exist.invalid").size == 0)
        @Expect(slow < Duration.second * 2)
    }

    @TestCase
    func case_connect_accept_close_loop_canary(): Unit {
        let server = TcpServerSocket(bindAt: 0)
        server.bind()
        let port = saPort(server.localAddress)
        var slow = Duration.Zero
        for (i in 0..100) {
            let s = DateTime.now()
            let c = TcpSocket("127.0.0.1", port)
            c.connect()
            let conn = server.accept()
            c.close()
            conn.close()
            let el = DateTime.now() - s
            if (el > slow) {
                slow = el
            }
        }
        server.close()
        @Expect(slow < Duration.second * 2)
    }

    @TestCase
    func case_read_timeout_loop_canary(): Unit {
        let server = TcpServerSocket(bindAt: 0)
        server.bind()
        let port = saPort(server.localAddress)
        var slow = Duration.Zero
        for (i in 0..100) {
            let s = DateTime.now()
            let c = TcpSocket("127.0.0.1", port)
            c.connect()
            let conn = server.accept()
            c.readTimeout = Some(Duration.millisecond * 30)
            var timedOut = false
            try {
                let _ = c.read(Array<Byte>(16, repeat: 0u8))
            } catch (e: SocketTimeoutException) {
                timedOut = true
            }
            @Expect(timedOut)
            c.close()
            conn.close()
            let el = DateTime.now() - s
            if (el > slow) {
                slow = el
            }
        }
        server.close()
        @Expect(slow < Duration.second * 2)
    }

    @TestCase
    func case_write_timeout_loop_canary(): Unit {
        let server = TcpServerSocket(bindAt: 0)
        server.bind()
        let port = saPort(server.localAddress)
        var slow = Duration.Zero
        for (i in 0..100) {
            let s = DateTime.now()
            let c = TcpSocket("127.0.0.1", port)
            c.connect()
            let conn = server.accept()
            c.writeTimeout = Some(Duration.millisecond * 30)
            var timedOut = false
            try {
                c.write(Array<Byte>(1024 * 1024, repeat: 0x5au8))
            } catch (e: SocketTimeoutException) {
                timedOut = true
            }
            @Expect(timedOut)
            c.close()
            conn.close()
            let el = DateTime.now() - s
            if (el > slow) {
                slow = el
            }
        }
        server.close()
        @Expect(slow < Duration.second * 2)
    }
}
