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
import std.runtime.*
import std.unittest.*
import std.unittest.testmacro.*

func trunc(s: String, n: Int64): String {
    return if (s.size <= n) { s } else { s[0..n] }
}

func gcPort(sa: SocketAddress): UInt16 {
    return (sa as IPSocketAddress).getOrThrow().port
}

func gcForce24(): Unit {
    for (i in 0..40) {
        let _ = Array<Byte>(4 * 1024 * 1024, repeat: 0u8)
    }
    var waited = 0
    while (isGCRunning() && waited < 100) {
        sleep(Duration.millisecond * 20)
        waited += 1
    }
    sleep(Duration.millisecond * 200)
}

func gcStorm24(n: Int64): Unit {
    for (i in 0..n) {
        let u = UdpSocket(bindAt: 0)
        u.bind()
        let s = TcpServerSocket(bindAt: 0)
        s.bind()
    }
    gcForce24()
    gcForce24()
}

@Test
public class Test_GcIoIntersectPorted {

    @TestCase
    func case_blocked_read_survives_gc_storm(): Unit {
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let serverTask = spawn {
            let server = TcpServerSocket(bindAt: 0)
            try {
                server.bind()
                portRef.store(Int64(gcPort(server.localAddress)))
                ready.dec()
                let conn = server.accept(timeout: Some(Duration.second * 10))
                sleep(Duration.millisecond * 800) // storm lands mid-block
                conn.write([0x11u8, 0x22u8, 0x33u8])
                sleep(Duration.millisecond * 300)
                conn.close()
            } catch (e: Exception) {
                println("[gs-srv] ${trunc("${e}", 60)}")
            } finally {
                server.close()
                done.dec()
            }
        }
        ready.waitUntilZero()
        let client = TcpSocket("127.0.0.1", UInt16(portRef.load()))
        client.connect()
        client.readTimeout = Some(Duration.second * 15)
        let readOk = AtomicBool(false)
        let dataOk = AtomicBool(false)
        let blockedRead = spawn {
            try {
                let rb = Array<Byte>(64, repeat: 0u8)
                let n = client.read(rb)
                readOk.store(n == 3)
                dataOk.store(rb[0] == 0x11u8 && rb[2] == 0x33u8)
            } catch (e: Exception) {
                println("[gs-read] threw: ${trunc(e.message, 60)}")
            }
        }
        sleep(Duration.millisecond * 300) // read now blocked
        gcStorm24(60)
        blockedRead.get()
        client.close()
        done.waitUntilZero()
        serverTask.get()
        @Expect(readOk.load())
        @Expect(dataOk.load())
    }

    @TestCase
    func case_blocked_write_survives_gc_storm(): Unit {
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let drained = AtomicInt64(-1)
        let serverTask = spawn {
            let server = TcpServerSocket(bindAt: 0)
            try {
                server.bind()
                portRef.store(Int64(gcPort(server.localAddress)))
                ready.dec()
                let conn = server.accept(timeout: Some(Duration.second * 10))
                sleep(Duration.millisecond * 2500) // stall the writer
                let buf = Array<Byte>(65536, repeat: 0u8)
                var total = 0
                conn.readTimeout = Some(Duration.second * 60)
                while (true) {
                    let n = conn.read(buf)
                    if (n <= 0) { break }
                    total += n
                }
                drained.store(Int64(total))
                conn.close()
            } catch (e: Exception) {
                println("[gw-srv] ${trunc("${e}", 60)}")
            } finally {
                server.close()
                done.dec()
            }
        }
        ready.waitUntilZero()
        let client = TcpSocket("127.0.0.1", UInt16(portRef.load()))
        client.connect()
        client.writeTimeout = Some(Duration.second * 120) // hang guard only, see round-27 margin note
        let blockedWrite = spawn {
            try {
                client.write(Array<Byte>(256 * 1024, repeat: 0xaau8))
            } catch (e: Exception) {
                println("[gw-write] threw: ${trunc(e.message, 60)}")
            }
        }
        sleep(Duration.millisecond * 300)
        gcStorm24(60)
        blockedWrite.get()
        client.close()
        done.waitUntilZero()
        serverTask.get()
        @Expect(drained.load() == 262144)
    }

    @TestCase
    func case_blocked_accept_survives_gc_storm(): Unit {
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let accepted = AtomicBool(false)
        let serverTask = spawn {
            let server = TcpServerSocket(bindAt: 0)
            try {
                server.bind()
                portRef.store(Int64(gcPort(server.localAddress)))
                ready.dec()
                let conn = server.accept(timeout: Some(Duration.second * 15))
                accepted.store(true)
                conn.close()
            } catch (e: Exception) {
                println("[ga-srv] ${trunc("${e}", 60)}")
            } finally {
                server.close()
                done.dec()
            }
        }
        ready.waitUntilZero()
        sleep(Duration.millisecond * 300) // accept now blocked
        gcStorm24(60)
        sleep(Duration.millisecond * 200)
        let client = TcpSocket("127.0.0.1", UInt16(portRef.load()))
        var connected = false
        try {
            client.connect(timeout: Some(Duration.second * 5))
            connected = true
        } catch (e: Exception) {
            println("[ga-cli] ${trunc(e.message, 50)}")
        }
        client.close()
        done.waitUntilZero()
        serverTask.get()
        @Expect(accepted.load())
        @Expect(connected)
    }
}
