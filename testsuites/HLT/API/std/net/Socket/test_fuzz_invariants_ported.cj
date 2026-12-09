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
import std.random.*
import std.collection.*
import std.runtime.*
import std.unittest.*
import std.unittest.testmacro.*

// Windows-only foreign symbols (kernel32). Everything referencing them must
// stay under the same @When gate, otherwise non-Windows builds fail to link.
@When[os == "Windows"]
foreign {
    func GetCurrentProcess(): CPointer<Unit>
    func GetProcessHandleCount(hProcess: CPointer<Unit>, lpdwCount: CPointer<UInt32>): Int32
    func free(ptr: CPointer<Unit>): Unit
    func malloc(size: UIntNative): CPointer<Unit>
}

@When[os == "Windows"]
func fzHandleCount(): Int64 {
    unsafe {
        let p = malloc(sizeOf<UInt32>())
        let cp = CPointer<UInt32>(p)
        let r = GetProcessHandleCount(GetCurrentProcess(), CPointer(cp))
        let v = Int64(cp.read())
        free(p)
        return if (r != 0) { v } else { -1 }
    }
}

func fzForceGc(): Unit {
    for (i in 0..30) {
        let _ = Array<Byte>(4 * 1024 * 1024, repeat: 0u8)
    }
    var waited = 0
    while (isGCRunning() && waited < 100) {
        sleep(Duration.millisecond * 20)
        waited += 1
    }
    sleep(Duration.millisecond * 200)
}

func fzAllowed(e: Exception): Bool {
    return (e is SocketException) || (e is SocketTimeoutException) ||
        (e is IllegalStateException) || (e is IllegalArgumentException) ||
        (e is OverflowException)
}

@When[os == "Windows"]
@Test
public class Test_FuzzInvariantsPorted {

    @TestCase
    func case_fuzz_invariants_hold(): Unit {
        let rng = Random(20241202)
        let h0 = fzHandleCount()
        var violations = 0
        var badDetail = ""
        let seqs: Int64 = 100

        let liveRef = AtomicInt64(0)
        let liveReady = SyncCounter(1)
        let liveDone = SyncCounter(1)
        let liveTask = spawn {
            let server = TcpServerSocket(bindAt: 0)
            try {
                server.bind()
                liveRef.store(Int64((server.localAddress as IPSocketAddress).getOrThrow().port))
                liveReady.dec()
                while (true) {
                    let conn = server.accept(timeout: Some(Duration.millisecond * 300))
                    conn.close()
                }
            } catch (e: Exception) {
            } finally {
                server.close()
                liveDone.dec()
            }
        }
        liveReady.waitUntilZero()

        var i: Int64 = 0
        while (i < seqs) {
            let sockets = ArrayList<TcpServerSocket>()
            let clients = ArrayList<TcpSocket>()
            let udps = ArrayList<UdpSocket>()
            let nOps = Int64(rng.nextUInt64() % 8) + 1
            var j: Int64 = 0
            while (j < nOps) {
                let op = Int64(rng.nextUInt64() % 11)
                if (op == 0) {
                    let s = TcpServerSocket(bindAt: 0)
                    sockets.add(s)
                } else if (op == 1) {
                    for (s in sockets) {
                        try { s.bind() } catch (e: Exception) {
                            if (!fzAllowed(e)) { violations += 1; badDetail = "bind ${e}" }
                        }
                    }
                } else if (op == 2) {
                    let pick = Int64(rng.nextUInt64() % 3)
                    var tgt = "127.0.0.1"
                    var p: UInt16 = 1
                    if (pick == 0) { p = UInt16(liveRef.load()) }
                    else if (pick == 1) { p = 1 }
                    try {
                        clients.add(TcpSocket(tgt, p))
                    } catch (e: Exception) {
                        if (!fzAllowed(e)) { violations += 1; badDetail = "ctor ${e}" }
                    }
                } else if (op == 3) {
                    for (c in clients) {
                        try { c.connect(timeout: Some(Duration.millisecond * 300)) } catch (e: Exception) {
                            if (!fzAllowed(e)) { violations += 1; badDetail = "connect ${e}" }
                        }
                    }
                } else if (op == 4) {
                    for (s in sockets) {
                        try {
                            let conn = s.accept(timeout: Some(Duration.millisecond * 100))
                            conn.close()
                        } catch (e: Exception) {
                            if (!fzAllowed(e)) { violations += 1; badDetail = "accept ${e}" }
                        }
                    }
                } else if (op == 5) {
                    for (c in clients) {
                        try {
                            c.readTimeout = Some(Duration.millisecond * 50)
                            let _ = c.read(Array<Byte>(32, repeat: 0u8))
                        } catch (e: Exception) {
                            if (!fzAllowed(e)) { violations += 1; badDetail = "read ${e}" }
                        }
                    }
                } else if (op == 6) {
                    for (c in clients) {
                        try {
                            c.writeTimeout = Some(Duration.millisecond * 200)
                            c.write([0x01u8, 0x02u8])
                        } catch (e: Exception) {
                            if (!fzAllowed(e)) { violations += 1; badDetail = "write ${e}" }
                        }
                    }
                } else if (op == 7) {
                    for (c in clients) {
                        try { c.close() } catch (e: Exception) {
                            if (!fzAllowed(e)) { violations += 1; badDetail = "close ${e}" }
                        }
                    }
                    clients.clear()
                } else if (op == 8) {
                    for (c in clients) {
                        let k = Int64(rng.nextUInt64() % 4)
                        try {
                            if (k == 0) { c.noDelay = (rng.nextUInt64() % 2) == 0 }
                            else if (k == 1) { c.linger = Some(Duration.second * 2) }
                            else if (k == 2) { c.linger = Some(Duration.second * -1) }
                            else { c.receiveBufferSize = 1 }
                        } catch (e: Exception) {
                            if (!fzAllowed(e)) { violations += 1; badDetail = "sockopt ${e}" }
                        }
                    }
                } else if (op == 9) {
                    try {
                        let u = UdpSocket(bindAt: 0)
                        u.bind()
                        udps.add(u)
                        u.sendTimeout = Some(Duration.millisecond * 100)
                        try {
                            u.sendTo(IPSocketAddress.parse("127.0.0.1:2"), [1u8, 2u8])
                        } catch (e: Exception) {
                            if (!fzAllowed(e)) { violations += 1; badDetail = "sendTo ${e}" }
                        }
                    } catch (e: Exception) {
                        if (!fzAllowed(e)) { violations += 1; badDetail = "udp ${e}" }
                    }
                } else {
                    for (s in sockets) { try { s.close() } catch (e: Exception) { } }
                    sockets.clear()
                    for (u in udps) { try { u.close() } catch (e: Exception) { } }
                    udps.clear()
                }
                j += 1
            }
            for (s in sockets) { try { s.close() } catch (e: Exception) { } }
            for (c in clients) { try { c.close() } catch (e: Exception) { } }
            for (u in udps) { try { u.close() } catch (e: Exception) { } }
            i += 1
        }

        fzForceGc()
        let delta = fzHandleCount() - h0
        liveDone.waitUntilZero()
        liveTask.get()
        @Expect(violations == 0)
        @Expect(delta < 30)
        if (violations > 0) {
            println("[fuzz] violations=${violations} first=${badDetail}")
        }
    }
}
