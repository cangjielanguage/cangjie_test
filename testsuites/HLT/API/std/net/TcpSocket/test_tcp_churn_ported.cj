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
public class Test_TcpChurnPorted {

    @TestCase
    func case_ephemeral_churn_2000(): Unit {
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let acceptCount = AtomicInt64(0)
        let st = spawn {
            let server = TcpServerSocket(bindAt: 0)
            try {
                server.bind()
                portRef.store(Int64(saPort(server.localAddress)))
                ready.dec()
                for (i in 1..2001) {
                    let conn = server.accept(timeout: Some(Duration.second * 10))
                    acceptCount.fetchAdd(1)
                    conn.close()
                }
            } catch (e: Exception) {
                println("[churn-srv] ${e}")
            } finally {
                done.dec()
            }
        }
        ready.waitUntilZero()
        let port = UInt16(portRef.load())
        var ok = 0
        let t0 = DateTime.now()
        for (i in 1..2001) {
            let c = TcpSocket("127.0.0.1", port)
            try {
                c.connect()
                ok += 1
            } catch (e: Exception) {
            }
            c.close()
        }
        @Expect(ok == 2000)
        done.waitUntilZero()
        st.get()
        @Expect(acceptCount.load() == 2000)
        @Expect(DateTime.now() - t0 < Duration.second * 60)
    }
}
