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

@When[os == "Windows"]
func isWindows(): Bool { true }
@When[os != "Windows"]
func isWindows(): Bool { false }

func saPort(sa: SocketAddress): UInt16 {
    return (sa as IPSocketAddress).getOrThrow().port
}

@Test
public class Test_TcpBacklogClosePorted {

    @TestCase
    func case_backlog_pending_after_server_close(): Unit {
        if (!isWindows()) { return } // WSA codes 10054/10061 are Windows-specific
        let server = TcpServerSocket(bindAt: 0)
        server.backlogSize = 2
        server.bind()
        let port = saPort(server.localAddress)

        let c1 = TcpSocket("127.0.0.1", port)
        c1.connect()
        let c2 = TcpSocket("127.0.0.1", port)
        c2.connect()
        sleep(Duration.millisecond * 200)

        server.close()
        sleep(Duration.millisecond * 300)

        for (c in [c1, c2]) {
            var write10054 = false
            try {
                c.write([1u8, 2u8])
            } catch (e: SocketException) {
                write10054 = "${e}".contains("10054")
            }
            @Expect(write10054)
        }
        for (c in [c1, c2]) {
            c.readTimeout = Some(Duration.second * 1)
            var read10054 = false
            try {
                let _ = c.read(Array<Byte>(8, repeat: 0u8))
            } catch (e: SocketTimeoutException) {
                read10054 = false
            } catch (e: SocketException) {
                read10054 = "${e}".contains("10054")
            }
            @Expect(read10054)
        }

        var refused = false
        try {
            let c3 = TcpSocket("127.0.0.1", port)
            c3.connect()
            c3.close()
        } catch (e: SocketException) {
            refused = "${e}".contains("10061")
        }
        @Expect(refused)

        c1.close()
        c2.close()
    }
}
