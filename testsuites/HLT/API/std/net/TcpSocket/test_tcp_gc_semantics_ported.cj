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

foreign {
    func GetCurrentProcess(): CPointer<Unit>
    func GetProcessHandleCount(hProcess: CPointer<Unit>, lpdwCount: CPointer<UInt32>): Int32
    func free(ptr: CPointer<Unit>): Unit
    func malloc(size: UIntNative): CPointer<Unit>
}

func gcHandleCount(): Int64 {
    unsafe {
        let p = malloc(sizeOf<UInt32>())
        let cp = CPointer<UInt32>(p)
        let r = GetProcessHandleCount(GetCurrentProcess(), CPointer(cp))
        let v = Int64(cp.read())
        free(p)
        return if (r != 0) { v } else { -1 }
    }
}

func saPort(sa: SocketAddress): UInt16 {
    return (sa as IPSocketAddress).getOrThrow().port
}

func gcForce(): Unit {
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

@Test
public class Test_TcpGcSemanticsPorted {

    @TestCase
    func case_gc_control_explicit_close(): Unit {
        let server = TcpServerSocket(bindAt: 0)
        server.bind()
        let port = saPort(server.localAddress)
        let h0 = gcHandleCount()
        for (i in 0..50) {
            let c = TcpSocket("127.0.0.1", port)
            c.connect()
            let conn = server.accept()
            c.close()
            conn.close()
        }
        let delta = gcHandleCount() - h0
        server.close()
        @Expect(delta < 25)
    }

    @TestCase
    func case_unclosed_socket_gc_reclaimed(): Unit {
        let server = TcpServerSocket(bindAt: 0)
        server.bind()
        let port = saPort(server.localAddress)
        let h0 = gcHandleCount()
        for (i in 0..50) {
            let c = TcpSocket("127.0.0.1", port)
            c.connect()
            let _ = server.accept()
        }
        gcForce()
        gcForce()
        let delta = gcHandleCount() - h0
        server.close()
        @Expect(delta < 25)
    }
}
