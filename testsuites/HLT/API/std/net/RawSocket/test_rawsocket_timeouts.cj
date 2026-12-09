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

func rawStreamAvailable(): Bool {
    try {
        let s = RawSocket(SocketDomain.IPV4, SocketType.STREAM, ProtocolType.TCP)
        s.close()
        return true
    } catch (e: Exception) {
        println("SKIP: raw stream socket unavailable (privilege/sandbox)")
        return false
    }
}

func makeV4Addr(port: UInt16, b0: Byte, b1: Byte, b2: Byte, b3: Byte): RawAddress {
    let addrBytes = Array<Byte>(16, repeat: 0)
    addrBytes[0] = 2
    addrBytes[1] = 0
    addrBytes[2] = Byte(port >> 8)
    addrBytes[3] = Byte(port & 0xFF)
    addrBytes[4] = b0
    addrBytes[5] = b1
    addrBytes[6] = b2
    addrBytes[7] = b3
    return RawAddress(addrBytes)
}

func saPort(sa: SocketAddress): UInt16 {
    return (sa as IPSocketAddress).getOrThrow().port
}

@When[os == "Windows"]
func isWindows(): Bool {
    return true
}

@When[os != "Windows"]
func isWindows(): Bool {
    return false
}

@Test
public class Test_RawSocketTimeouts {

    @TestCase
    func case_raw_readtimeout_honored(): Unit {
    if (!rawStreamAvailable()) { return }
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let serverTask = spawn {
            let server = TcpServerSocket(bindAt: 0)
            try {
                server.bind()
                portRef.store(Int64(saPort(server.localAddress)))
                ready.dec()
                let conn = server.accept(timeout: Some(Duration.second * 3))
                sleep(Duration.millisecond * 800)
                conn.write(Array<UInt8>(16, repeat: 0x88))
                sleep(Duration.millisecond * 300)
                conn.close()
            } catch (e: Exception) {
                println("[case_raw_readtimeout_honored] server: ${e}")
            } finally {
                server.close()
                done.dec()
            }
        }
        ready.waitUntilZero()
        let raw = RawSocket(SocketDomain.IPV4, SocketType.STREAM, ProtocolType.TCP)
        raw.readTimeout = Some(Duration.millisecond * 500)
        var timeoutFired = false
        raw.connect(makeV4Addr(UInt16(portRef.load()), 127, 0, 0, 1), timeout: Some(Duration.second * 3))
        try {
            let _ = raw.receive(Array<UInt8>(64, repeat: 0), 0)
        } catch (e: SocketTimeoutException) {
            timeoutFired = true
        }
        @Expect(timeoutFired)
        raw.readTimeout = Some(Duration.second * 2)
        var got: Int64 = -1
        try {
            got = raw.receive(Array<UInt8>(64, repeat: 0), 0)
        } catch (e: Exception) {
            println("[case_raw_readtimeout_honored] data-read: ${e}")
        }
        @Expect(got == 16)
        raw.close()
        done.waitUntilZero()
        serverTask.get()
    }

    @TestCase
    func case_raw_connect_refused_not_masked(): Unit {
    if (!rawStreamAvailable()) { return }
        let doomed = TcpServerSocket(bindAt: 0)
        doomed.bind()
        let dport = saPort(doomed.localAddress)
        doomed.close()
        let raw = RawSocket(SocketDomain.IPV4, SocketType.STREAM, ProtocolType.TCP)
        var refused = false
        var msg = ""
        try {
            raw.connect(makeV4Addr(dport, 127, 0, 0, 1), timeout: Some(Duration.second * 3))
        } catch (e: SocketException) {
            refused = true
            msg = "${e}"
        }
        @Expect(refused)
        @Expect(!isWindows() || msg.contains("10061"))
        raw.close()
        let raw2 = RawSocket(SocketDomain.IPV4, SocketType.STREAM, ProtocolType.TCP)
        var refused2 = false
        var msg2 = ""
        try {
            raw2.connect(makeV4Addr(dport, 127, 0, 0, 1))
        } catch (e: SocketException) {
            refused2 = true
            msg2 = "${e}"
        }
        @Expect(refused2)
        @Expect(!isWindows() || msg2.contains("10061"))
        raw2.close()
    }

    @TestCase
    func case_raw_write_after_eof(): Unit {
    if (!rawStreamAvailable()) { return }
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let serverTask = spawn {
            let server = TcpServerSocket(bindAt: 0)
            try {
                server.bind()
                portRef.store(Int64(saPort(server.localAddress)))
                ready.dec()
                let conn = server.accept(timeout: Some(Duration.second * 3))
                sleep(Duration.millisecond * 300)
                conn.close()
            } catch (e: Exception) {
                println("[case_raw_write_after_eof] server: ${e}")
            } finally {
                server.close()
                done.dec()
            }
        }
        ready.waitUntilZero()
        let raw = RawSocket(SocketDomain.IPV4, SocketType.STREAM, ProtocolType.TCP)
        raw.connect(makeV4Addr(UInt16(portRef.load()), 127, 0, 0, 1), timeout: Some(Duration.second * 3))
        var eof = -1
        try {
            eof = raw.receive(Array<UInt8>(64, repeat: 0), 0)
        } catch (e: Exception) {
            println("[case_raw_write_after_eof] EOF read: ${e}")
        }
        @Expect(eof == 0)
        var sent = false
        try {
            raw.send(Array<UInt8>(8, repeat: 0x99), 0)
            sent = true
        } catch (e: Exception) {
            sent = false
        }
        @Expect(sent)
        raw.close()
        done.waitUntilZero()
        serverTask.get()
    }
}
