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

foreign {
    func free(ptr: CPointer<Unit>): Unit
    func malloc(size: UIntNative): CPointer<Unit>
}

func strataV6(port: UInt16, addr16: Array<Byte>, scope: UInt32): RawAddress {
    let b = Array<Byte>(28, repeat: 0)
    b[0] = 23
    b[1] = 0
    b[2] = Byte(port >> 8)
    b[3] = Byte(port & 0xFF)
    for (i in 0..16) { b[8 + i] = addr16[i] }
    b[24] = Byte(scope >> 24)
    b[25] = Byte((scope >> 16) & 0xFF)
    b[26] = Byte((scope >> 8) & 0xFF)
    b[27] = Byte(scope & 0xFF)
    return RawAddress(b)
}

func strataPort(addr: RawAddress): UInt16 {
    let bytes = addr.addr
    return UInt16(bytes[2]) * 256 + UInt16(bytes[3])
}

func strataLoopback16(): Array<Byte> {
    let b = Array<Byte>(16, repeat: 0)
    b[15] = 1
    return b
}

func strataScoped16(): Array<Byte> {
    let b = Array<Byte>(16, repeat: 0)
    b[15] = 1
    return b
}

@Test
public class Test_RawV6Ported {

    @TestCase
    func case_raw_v6_connect_unscoped(): Unit {
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let serverTask = spawn {
            let server = TcpServerSocket(bindAt: IPSocketAddress.parse("[::1]:0"))
            try {
                server.bind()
                portRef.store(Int64((server.localAddress as IPSocketAddress).getOrThrow().port))
                ready.dec()
                let conn = server.accept(timeout: Some(Duration.second * 3))
                conn.close()
            } catch (e: Exception) {
                println("[server6] no client: ${e.message}")
            } finally {
                server.close()
                done.dec()
            }
        }
        ready.waitUntilZero()
        let port = UInt16(portRef.load())

        let client = RawSocket(SocketDomain.IPV6, SocketType.STREAM, ProtocolType.TCP)
        var connected = false
        try {
            client.connect(strataV6(port, strataLoopback16(), 0), timeout: Some(Duration.second * 2))
            connected = true
        } catch (e: Exception) {
            println("[raw-v6-connect] threw: ${e.message}")
        }
        client.close()
        @Expect(connected)
        done.waitUntilZero()
        serverTask.get()
    }

    @TestCase
    func case_raw_v6_bind_unscoped(): Unit {
        let client = RawSocket(SocketDomain.IPV6, SocketType.STREAM, ProtocolType.TCP)
        var bound = false
        var portOk = false
        try {
            client.bind(strataV6(0, strataLoopback16(), 0))
            bound = true
            portOk = strataPort(client.localAddress) > 0
            client.close()
        } catch (e: Exception) {
            println("[raw-v6-bind] threw: ${e.message}")
        }
        @Expect(bound)
        @Expect(portOk)
    }

    @TestCase
    func case_raw_v6_bind_scoped(): Unit {
        let client = RawSocket(SocketDomain.IPV6, SocketType.STREAM, ProtocolType.TCP)
        var bound = false
        try {
            client.bind(strataV6(0, strataScoped16(), 1))
            bound = true
            client.close()
        } catch (e: Exception) {
            println("[raw-v6-bind-scoped] threw: ${e.message}")
        }
        @Expect(bound)
    }
}
