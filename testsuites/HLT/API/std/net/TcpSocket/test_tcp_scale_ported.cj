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

const N = 72

@Test
public class Test_TcpScalePorted {

    @TestCase
    func case_scale_beyond_setsize_no_stall(): Unit {
        let server = TcpServerSocket(bindAt: 0)
        server.backlogSize = N
        server.bind()
        let port = saPort(server.localAddress)

        let clients = Array<TcpSocket>(N, repeat: TcpSocket("127.0.0.1", 0))
        var connected = 0
        for (i in 0..N) {
            let c = TcpSocket("127.0.0.1", port)
            try {
                c.connect(timeout: Some(Duration.second * 5))
                clients[i] = c
                connected += 1
            } catch (e: Exception) {
                println("[case_scale_beyond_setsize_no_stall] connect${i}: ${e}")
            }
        }
        @Expect(connected == N)

        let conns = Array<TcpSocket>(N, repeat: TcpSocket("127.0.0.1", 0))
        var accepted = 0
        for (i in 0..N) {
            try {
                conns[i] = server.accept(timeout: Some(Duration.second * 5))
                accepted += 1
            } catch (e: Exception) {
                println("[case_scale_beyond_setsize_no_stall] accept${i}: ${e}")
            }
        }
        @Expect(accepted == N)

        var targeted = 0
        for (i in 0..N) {
            if (i % 2 == 0) {
                try {
                    conns[i].write(Array<UInt8>(10, repeat: 0x66))
                    targeted += 1
                } catch (e: Exception) {
                    println("[case_scale_beyond_setsize_no_stall] send${i}: ${e}")
                }
            }
        }
        @Expect(targeted == N / 2)

        let gotData = AtomicInt64(0)
        let stalled = AtomicInt64(0)
        let controlOk = AtomicInt64(0)
        let done = SyncCounter(N)
        for (i in 0..N) {
            let idx = i
            spawn {
                let c = clients[idx]
                c.readTimeout = Some(Duration.second * 3)
                try {
                    let n = c.read(Array<UInt8>(64, repeat: 0))
                    if (n == 10) {
                        gotData.fetchAdd(1)
                    }
                } catch (e: Exception) {
                    if ("${e}".contains("timeout")) {
                        if (idx % 2 == 0) {
                            stalled.fetchAdd(1) // targeted but never woke: stall
                        } else {
                            controlOk.fetchAdd(1)
                        }
                    }
                }
                done.dec()
            }
        }
        done.waitUntilZero()
        @Expect(gotData.load() == N / 2)
        @Expect(stalled.load() == 0)
        @Expect(controlOk.load() == N / 2)

        for (i in 0..N) {
            try { clients[i].close() } catch (e: Exception) { }
            try { conns[i].close() } catch (e: Exception) { }
        }
        var recovered = false
        try {
            let fresh = TcpServerSocket(bindAt: 0)
            fresh.bind()
            recovered = true
            fresh.close()
        } catch (e: Exception) {
            recovered = false
        }
        @Expect(recovered)
        server.close()
    }
}
