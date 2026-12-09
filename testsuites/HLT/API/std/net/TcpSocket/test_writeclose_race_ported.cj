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
public class Test_WriteCloseRacePorted {

    @TestCase
    func case_close_wake_blocked_write_loop(): Unit {
        var exWakes = 0
        var maxRound = 0
        for (r in 0..15) {
            let server = TcpServerSocket(bindAt: 0)
            server.bind()
            let port = saPort(server.localAddress)
            let c = TcpSocket("127.0.0.1", port)
            c.connect()
            c.writeTimeout = Some(Duration.second * 2)
            let wDone = SyncCounter(1)
            let outcome = AtomicInt64(-1) // 1=exception wake, 2=complete
            let w = spawn {
                try {
                    c.write(Array<Byte>(4 * 1024 * 1024, repeat: 0x11u8))
                    outcome.store(2)
                } catch (e: Exception) {
                    outcome.store(1)
                }
                wDone.dec()
            }
            sleep(Duration.millisecond * 120)
            let t0 = DateTime.now()
            c.close()
            wDone.waitUntilZero()
            let ms = (DateTime.now() - t0).toMilliseconds()
            if (ms > maxRound) { maxRound = ms }
            if (outcome.load() == 1) { exWakes += 1 }
            w.get()
            server.close()
        }
        @Expect(exWakes == 15)
        @Expect(maxRound < 1500)
    }

    @TestCase
    func case_mutate_mid_block_write_loop(): Unit {
        var terminated = 0
        var maxRound = 0
        for (r in 0..8) {
            let server = TcpServerSocket(bindAt: 0)
            server.bind()
            let port = saPort(server.localAddress)
            let c = TcpSocket("127.0.0.1", port)
            c.connect()
            c.writeTimeout = Some(Duration.second * 2)
            let wDone = SyncCounter(1)
            let w = spawn {
                try {
                    c.write(Array<Byte>(4 * 1024 * 1024, repeat: 0x22u8))
                } catch (e: Exception) { }
                wDone.dec()
            }
            sleep(Duration.millisecond * 120)
            let t0 = DateTime.now()
            let mutator = spawn {
                var v = 0
                while (v < 10) {
                    try {
                        c.writeTimeout = if (v % 2 == 0) {
                            Some(Duration.millisecond * 100)
                        } else {
                            Some(Duration.second * 1)
                        }
                    } catch (e: Exception) { break }
                    sleep(Duration.millisecond * 50)
                    v += 1
                }
            }
            sleep(Duration.millisecond * 480)
            c.close()
            wDone.waitUntilZero()
            mutator.get()
            let ms = (DateTime.now() - t0).toMilliseconds()
            if (ms > maxRound) { maxRound = ms }
            terminated += 1
            server.close()
        }
        @Expect(terminated == 8)
        @Expect(maxRound < 2500)
    }
}
