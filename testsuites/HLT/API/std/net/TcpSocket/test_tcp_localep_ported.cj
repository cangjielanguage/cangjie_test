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
import std.unittest.*
import std.unittest.testmacro.*

func saPort(sa: SocketAddress): UInt16 {
    return (sa as IPSocketAddress).getOrThrow().port
}

func saAddr(sa: SocketAddress): String {
    return ((sa as IPSocketAddress).getOrThrow()).address.toString()
}

@Test
public class Test_TcpLocalEpPorted {

    @TestCase
    func case_accepted_localep_wildcard_server(): Unit {
        let server = TcpServerSocket(bindAt: 0)
        server.bind()
        let sport = saPort(server.localAddress)
        let c = TcpSocket("127.0.0.1", sport)
        c.connect(timeout: Some(Duration.second * 2))
        let accepted = server.accept(timeout: Some(Duration.second * 2))
        let al = (accepted.localAddress as IPSocketAddress).getOrThrow()
        @Expect(saAddr(accepted.localAddress) == "127.0.0.1")
        @Expect(al.port == sport)
        c.close()
        accepted.close()
        server.close()
    }

    @TestCase
    func case_accepted_localep_specific_server(): Unit {
        let server = TcpServerSocket(bindAt: IPSocketAddress(IPv4Address.parse("127.0.0.1"), 0))
        server.bind()
        let sport = saPort(server.localAddress)
        let c = TcpSocket("127.0.0.1", sport)
        c.connect(timeout: Some(Duration.second * 2))
        let accepted = server.accept(timeout: Some(Duration.second * 2))
        let al = (accepted.localAddress as IPSocketAddress).getOrThrow()
        @Expect(saAddr(accepted.localAddress) == "127.0.0.1")
        @Expect(al.port == sport)
        c.close()
        accepted.close()
        server.close()
    }

    @TestCase
    func case_accepted_remote_client_addr(): Unit {
        let server = TcpServerSocket(bindAt: 0)
        server.bind()
        let sport = saPort(server.localAddress)
        let c = TcpSocket("127.0.0.1", sport)
        c.connect(timeout: Some(Duration.second * 2))
        let accepted = server.accept(timeout: Some(Duration.second * 2))
        @Expect(saAddr(accepted.remoteAddress) == "127.0.0.1")
        @Expect(saPort(accepted.remoteAddress) == saPort(c.localAddress))
        c.close()
        accepted.close()
        server.close()
    }

    @TestCase
    func case_reconnect_on_connected_fails(): Unit {
        let server = TcpServerSocket(bindAt: 0)
        server.bind()
        let sport = saPort(server.localAddress)
        let c = TcpSocket("127.0.0.1", sport)
        c.connect(timeout: Some(Duration.second * 2))
        var threw = false
        var msg = ""
        try {
            c.connect(timeout: Some(Duration.second * 1))
        } catch (e: Exception) {
            threw = true
            msg = "${e}"
        }
        @Expect(threw)
        @Expect(msg.contains("already connected"))
        c.close()
        server.close()
    }
}
