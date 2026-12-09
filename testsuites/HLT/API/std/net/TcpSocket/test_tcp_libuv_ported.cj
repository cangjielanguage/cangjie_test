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

@Test
public class Test_TcpLibuvPorted {

    @TestCase
    func case_write_read_after_failed_connect_prompt_fail(): Unit {
        let doomed = TcpServerSocket(bindAt: 0)
        doomed.bind()
        let dport = saPort(doomed.localAddress)
        doomed.close()
        let c = TcpSocket("127.0.0.1", dport)
        var connectThrew = false
        let t0 = DateTime.now()
        try {
            c.connect()  // blocking: refused fast-fails (timeout path is the issue-01 mask, not re-tested here)
        } catch (e: Exception) {
            connectThrew = true
        }
        @Expect(connectThrew)
        c.writeTimeout = Some(Duration.second * 2)
        var writeThrew = false
        var writeMsg = ""
        let tWrite = DateTime.now()
        try {
            c.write([1u8, 2u8, 3u8, 4u8])
        } catch (e: SocketException) {
            writeThrew = true
            writeMsg = e.message
        }
        @Expect(writeThrew)
        @Expect(writeMsg.contains("not connected"))
        @Expect(DateTime.now() - tWrite < Duration.second * 3)
        c.readTimeout = Some(Duration.second * 2)
        var readThrew = false
        let t1 = DateTime.now()
        try {
            let _ = c.read(Array<Byte>(4, repeat: 0u8))
        } catch (e: SocketException) {
            readThrew = true
        }
        @Expect(readThrew)
        @Expect(DateTime.now() - t1 < Duration.second * 3)
        c.close()
    }
}
