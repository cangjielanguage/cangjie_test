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
public class Test_TcpZoneConnect {

    @TestCase
    func case_no_zone_connect(): Unit {
        try (server = TcpServerSocket(bindAt: IPSocketAddress.parse("[::1]:0"))) {
            server.bind()
            let port = saPort(server.localAddress)
            let ready = SyncCounter(1)
            let done = SyncCounter(1)
            let connected = AtomicBool(false)
            let serverTask = spawn {
                try {
                    let conn = server.accept(timeout: Some(Duration.second * 3))
                    connected.store(true)
                    conn.close()
                } catch (e: Exception) {
                } finally {
                    server.close()
                    done.dec()
                }
            }
            let client = TcpSocket("::1", port)
            client.connect(timeout: Some(Duration.second * 3))
            client.close()
            done.waitUntilZero()
            serverTask.get()
            @Expect(connected.load())
        }
    }

    @TestCase
    func case_connect_with_zone(): Unit {
        try (server = TcpServerSocket(bindAt: IPSocketAddress.parse("[::1]:0"))) {
            server.bind()
            let port = saPort(server.localAddress)
            let ready = SyncCounter(1)
            let done = SyncCounter(1)
            let connected = AtomicBool(false)
            let serverTask = spawn {
                try {
                    let conn = server.accept(timeout: Some(Duration.second * 3))
                    connected.store(true)
                    conn.close()
                } catch (e: Exception) {
                } finally {
                    server.close()
                    done.dec()
                }
            }
            let client = TcpSocket("::1%1", port)
            var ok = false
            try {
                client.connect(timeout: Some(Duration.second * 3))
                ok = true
            } catch (e: SocketException) {
                ok = false
            }
            client.close()
            done.waitUntilZero()
            serverTask.get()
            @Expect(ok)
            @Expect(connected.load())
        }
    }

    @TestCase
    func case_mapped_literal_fast_fail(): Unit {
        try (server = TcpServerSocket(bindAt: IPSocketAddress.parse("[::1]:0"))) {
            server.bind()
            let port = saPort(server.localAddress)
            var connectNoHang = false
            let cm = TcpSocket("::ffff:127.0.0.1", port)
            let start = DateTime.now()
            try {
                cm.connect(timeout: Some(Duration.second * 3))
                connectNoHang = DateTime.now() - start < Duration.second * 3
            } catch (e: SocketException) {
                connectNoHang = DateTime.now() - start < Duration.second * 3
            }
            cm.close()
            @Expect(connectNoHang)
            var bindNoHang = false
            let sm = TcpServerSocket(bindAt: IPSocketAddress.parse("[::ffff:127.0.0.1]:0"))
            try {
                sm.bind()
                bindNoHang = true
                sm.close()
            } catch (e: SocketException) {
                bindNoHang = true
            }
            @Expect(bindNoHang)
            server.close()
        }
    }
}
