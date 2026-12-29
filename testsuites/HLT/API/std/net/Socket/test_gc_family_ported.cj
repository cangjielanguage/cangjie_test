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
import std.fs.*
import std.unittest.*
import std.unittest.testmacro.*

@When[os == "Windows"]
foreign {
    func GetCurrentProcess(): CPointer<Unit>
    func GetProcessHandleCount(hProcess: CPointer<Unit>, lpdwCount: CPointer<UInt32>): Int32
    func free(ptr: CPointer<Unit>): Unit
    func malloc(size: UIntNative): CPointer<Unit>
}

@When[os == "Windows"]
func famHandleCount(): Int64 {
    unsafe {
        let p = malloc(sizeOf<UInt32>())
        let cp = CPointer<UInt32>(p)
        let r = GetProcessHandleCount(GetCurrentProcess(), CPointer(cp))
        let v = Int64(cp.read())
        free(p)
        return if (r != 0) { v } else { -1 }
    }
}

@When[os != "Windows"]
func famHandleCount(): Int64 {
    try {
        return Int64(Directory.readFrom("/proc/self/fd").size)
    } catch (_: Exception) {
    }
    try {
        return Int64(Directory.readFrom("/dev/fd").size)
    } catch (_: Exception) {
    }
    return -1
}

func famForceGc(): Unit {
    for (i in 0..40) {
        let _ = Array<Byte>(4 * 1024 * 1024, repeat: 0u8)
    }
    var waited = 0
    while (isGCRunning() && waited < 100) {
        sleep(Duration.millisecond * 20)
        waited += 1
    }
    sleep(Duration.millisecond * 500)
}

func famRawV4Any(): RawAddress {
    let b = Array<Byte>(16, repeat: 0)
    b[0] = 2
    b[4] = 127
    b[7] = 1
    return RawAddress(b)
}

@Test
public class Test_GcFamilyPorted {

    @TestCase
    func case_gc_family_explicit_close_control(): Unit {
        let h0 = famHandleCount()
        for (i in 0..50) {
            let u = UdpSocket(bindAt: 0)
            u.bind()
            u.close()
            let s = TcpServerSocket(bindAt: 0)
            s.bind()
            s.close()
            let w = RawSocket(SocketDomain.IPV4, SocketType.DATAGRAM, ProtocolType.UDP)
            w.bind(famRawV4Any())
            w.close()
        }
        let delta = famHandleCount() - h0
        @Expect(delta < 25)
    }

    @TestCase
    func case_udp_unclosed_gc_reclaimed(): Unit {
        let h0 = famHandleCount()
        for (i in 0..50) {
            let u = UdpSocket(bindAt: 0)
            u.bind()
        }
        famForceGc()
        famForceGc()
        let delta = famHandleCount() - h0
        @Expect(delta < 25)
    }

    @TestCase
    func case_server_unclosed_gc_reclaimed(): Unit {
        let h0 = famHandleCount()
        for (i in 0..50) {
            let s = TcpServerSocket(bindAt: 0)
            s.bind()
        }
        famForceGc()
        famForceGc()
        let delta = famHandleCount() - h0
        @Expect(delta < 25)
    }

    @TestCase
    func case_raw_unclosed_gc_reclaimed(): Unit {
        let h0 = famHandleCount()
        for (i in 0..50) {
            let w = RawSocket(SocketDomain.IPV4, SocketType.DATAGRAM, ProtocolType.UDP)
            w.bind(famRawV4Any())
        }
        famForceGc()
        famForceGc()
        let delta = famHandleCount() - h0
        @Expect(delta < 25)
    }
}
