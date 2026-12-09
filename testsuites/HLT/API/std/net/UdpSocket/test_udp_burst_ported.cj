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

func burstPort(sa: SocketAddress): UInt16 {
    return (sa as IPSocketAddress).getOrThrow().port
}

func burstPayload(seq: Int64, magic: UInt8): Array<Byte> {
    let b = Array<Byte>(16, repeat: magic)
    b[0] = Byte((seq >> 24) & 0xFF)
    b[1] = Byte((seq >> 16) & 0xFF)
    b[2] = Byte((seq >> 8) & 0xFF)
    b[3] = Byte(seq & 0xFF)
    return b
}

func burstSeq(b: Array<Byte>, n: Int64): Int64 {
    if (n < 4) { return -1 }
    return (Int64(b[0]) << 24) | (Int64(b[1]) << 16) | (Int64(b[2]) << 8) | Int64(b[3])
}

@When[os == "Windows"]
@Test
public class Test_UdpBurstPorted {

    @TestCase
    func case_burst_single_sender_ordered(): Unit {
        let rportRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let received = AtomicInt64(-1)
        let ordered = AtomicBool(false)
        let serverTask = spawn {
            let u = UdpSocket(bindAt: 0)
            try {
                u.bind()
                rportRef.store(Int64(burstPort(u.localAddress)))
                ready.dec()
                var got = 0
                var inOrder = true
                var lastSeq = -1
                let buf = Array<Byte>(64, repeat: 0u8)
                u.receiveTimeout = Some(Duration.second * 3)
                while (got < 1000) {
                    let (_, n) = u.receiveFrom(buf)
                    got += 1
                    let s = burstSeq(buf, n)
                    if (s <= lastSeq) { inOrder = false }
                    lastSeq = s
                }
                received.store(Int64(got))
                ordered.store(inOrder)
            } catch (e: Exception) {
                println("[recv1] got=${received.load()} ${e.message}")
            } finally {
                u.close()
                done.dec()
            }
        }
        ready.waitUntilZero()
        let sender = UdpSocket(bindAt: 0)
        sender.bind()
        for (i in 0..1000) {
            sender.sendTo(IPSocketAddress.parse("127.0.0.1:${rportRef.load()}"), burstPayload(Int64(i), 0xa5u8))
        }
        sender.close()
        done.waitUntilZero()
        serverTask.get()
        @Expect(received.load() == 1000)
        @Expect(ordered.load())
    }

    @TestCase
    func case_burst_concurrent_senders(): Unit {
        let rportRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let received = AtomicInt64(-1)
        let perSenderOrdered = AtomicBool(false)
        let serverTask = spawn {
            let u = UdpSocket(bindAt: 0)
            try {
                u.bind()
                rportRef.store(Int64(burstPort(u.localAddress)))
                ready.dec()
                var got = 0
                var inOrder = true
                let last = Array<Int64>(4, repeat: -1)
                let buf = Array<Byte>(64, repeat: 0u8)
                u.receiveTimeout = Some(Duration.second * 5)
                while (got < 1000) {
                    let (_, n) = u.receiveFrom(buf)
                    got += 1
                    let s = burstSeq(buf, n)
                    let m = Int64(buf[15]) - Int64(0xb0u8)
                    if (m >= 0 && m < 4) {
                        if (s <= last[m]) { inOrder = false }
                        last[m] = s
                    }
                }
                received.store(Int64(got))
                perSenderOrdered.store(inOrder)
            } catch (e: Exception) {
                println("[recv2] got=${received.load()} ${e.message}")
            } finally {
                u.close()
                done.dec()
            }
        }
        ready.waitUntilZero()
        let receiverPort = UInt16(rportRef.load())
        let sendDone = SyncCounter(4)
        for (t in 0..4) {
            let magic = UInt8(0xb0) + UInt8(t)
            spawn {
                let s = UdpSocket(bindAt: 0)
                try {
                    s.bind()
                    for (i in 0..250) {
                        s.sendTo(IPSocketAddress.parse("127.0.0.1:${receiverPort}"), burstPayload(Int64(i), magic))
                    }
                } catch (e: Exception) {
                    println("[send2] ${e.message}")
                } finally {
                    s.close()
                    sendDone.dec()
                }
            }
        }
        sendDone.waitUntilZero()
        done.waitUntilZero()
        serverTask.get()
        @Expect(received.load() == 1000)
        @Expect(perSenderOrdered.load())
    }

    @TestCase
    func case_close_wakes_blocked_receive(): Unit {
        let started = SyncCounter(1)
        let elapsedRef = AtomicInt64(-1)
        let wokeWithException = AtomicBool(false)
        let u = UdpSocket(bindAt: 0)
        u.bind()
        let peer = UdpSocket(bindAt: 0)
        peer.bind()
        u.connect(IPSocketAddress.parse("127.0.0.1:${burstPort(peer.localAddress)}"))
        started.dec()
        let st = spawn {
            let t0 = DateTime.now()
            let buf = Array<Byte>(64, repeat: 0u8)
            try {
                let _ = u.receive(buf)
            } catch (e: SocketException) {
                wokeWithException.store(true)
            } catch (e: Exception) {
                println("[recv3] unexpected: ${e.message}")
            }
            elapsedRef.store((DateTime.now() - t0).toMilliseconds())
        }
        started.waitUntilZero()
        sleep(Duration.millisecond * 200)
        u.close()
        st.get()
        peer.close()
        @Expect(wokeWithException.load())
        @Expect(elapsedRef.load() < 2000)
    }
}
