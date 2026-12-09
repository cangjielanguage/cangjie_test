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

func trunc(s: String, n: Int64): String {
    return if (s.size <= n) { s } else { s[0..n] }
}

@Test
public class Test_DocConformancePorted {

    @TestCase
    func case_bind_to_device_memory_semantics(): Unit {
        let c = TcpSocket("127.0.0.1", 1)
        var ok = true
        try {
            c.bindToDevice = Some("eth0")
            ok = ok && c.bindToDevice == Some("eth0")
            c.bindToDevice = Some("not-an-iface-xyz")
            ok = ok && c.bindToDevice == Some("not-an-iface-xyz")
            c.bindToDevice = None
            ok = ok && c.bindToDevice == None
        } catch (e: Exception) {
            ok = false
            println("[d1] threw: ${trunc(e.message, 60)}")
        }
        c.close()
        @Expect(ok)
    }

    @TestCase
    func case_backlog_size_post_bind_throws(): Unit {
        let s = TcpServerSocket(bindAt: 0)
        s.bind()
        var threw = false
        var msgOk = false
        try {
            s.backlogSize = 7
        } catch (e: SocketException) {
            threw = true
            msgOk = e.message.contains("bound")
        }
        var alive = false
        let port = (s.localAddress as IPSocketAddress).getOrThrow().port
        try {
            let c = TcpSocket("127.0.0.1", port)
            c.connect(timeout: Some(Duration.second * 2))
            alive = true
            c.close()
        } catch (e: Exception) {
            println("[d2-cli] ${trunc(e.message, 50)}")
        }
        s.close()
        @Expect(threw)
        @Expect(msgOk)
        @Expect(alive)
    }
}
