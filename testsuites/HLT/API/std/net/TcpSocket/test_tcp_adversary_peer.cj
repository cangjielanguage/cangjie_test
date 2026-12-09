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

func portFromRaw(addr: RawAddress): UInt16 {
    let bytes = addr.addr
    return UInt16(bytes[2]) * 256 + UInt16(bytes[3])
}

func saPort(sa: SocketAddress): UInt16 {
    return (sa as IPSocketAddress).getOrThrow().port
}

@When[os == "Windows"]
@Test
public class Test_TcpAdversaryPeer {

    static func armLinger0(conn: RawSocket): Bool {
        var armed = false
        unsafe {
            let vbuf = malloc(4)
            let lbuf = malloc(4)
            let vp = CPointer<Byte>(vbuf)
            let lp = CPointer<Int32>(lbuf)
            vp.write(0, 1u8)
            vp.write(1, 0u8)
            vp.write(2, 0u8)
            vp.write(3, 0u8)
            lp.write(0, 4)
            conn.setSocketOption(OptionLevel.SOCKET, OptionName.SO_LINGER, vp, 4)
            conn.getSocketOption(OptionLevel.SOCKET, OptionName.SO_LINGER, vp, lp)
            let onoff = vp.read(0)
            let secsLo = vp.read(2)
            let lenBack = lp.read(0)
            if (onoff == 1u8 && secsLo == 0u8 && lenBack == 4) {
                armed = true
            }
            free(vbuf)
            free(lbuf)
        }
        return armed
    }

    @TestCase
    func case_rst_with_pending_data(): Unit {
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let rstArmed = AtomicBool(false)
        let serverTask = spawn {
            var peer = RawSocket(SocketDomain.IPV4, SocketType.STREAM, ProtocolType.TCP)
            try {
                peer.bind(makeV4Addr(0, 127, 0, 0, 1))
                portRef.store(Int64(portFromRaw(peer.localAddress)))
                ready.dec()
                peer.listen(5)
                let conn = peer.accept(timeout: Some(Duration.second * 5))
                conn.send("rst-data-0123456789".toArray(), 0)
                sleep(Duration.millisecond * 300)
                rstArmed.store(armLinger0(conn))
                conn.close()
            } finally {
                peer.close()
                done.dec()
            }
        }
        ready.waitUntilZero()
        let client = TcpSocket("127.0.0.1", UInt16(portRef.load()))
        client.readTimeout = Some(Duration.second * 2)
        client.connect(timeout: Some(Duration.second * 3))
        let buf = Array<Byte>(64, repeat: 0u8)
        @Expect(client.read(buf) == 19)
        @Expect(String.fromUtf8(buf[0..19]) == "rst-data-0123456789")
        if (rstArmed.load()) {
            var resetErr = false
            try {
                let _ = client.read(buf)
            } catch (e: SocketException) {
                resetErr = true
            }
            @Expect(resetErr)
            var writeErr = false
            try {
                client.write([1u8, 2u8, 3u8])
            } catch (e: SocketException) {
                writeErr = true
            }
            @Expect(writeErr)
        }
        done.waitUntilZero()
        serverTask.get()
    }

    @TestCase
    func case_fin_with_data(): Unit {
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let serverTask = spawn {
            var peer = RawSocket(SocketDomain.IPV4, SocketType.STREAM, ProtocolType.TCP)
            try {
                peer.bind(makeV4Addr(0, 127, 0, 0, 1))
                portRef.store(Int64(portFromRaw(peer.localAddress)))
                ready.dec()
                peer.listen(5)
                let conn = peer.accept(timeout: Some(Duration.second * 5))
                conn.send("hello".toArray(), 0)
                conn.close()
            } finally {
                peer.close()
                done.dec()
            }
        }
        ready.waitUntilZero()
        let client = TcpSocket("127.0.0.1", UInt16(portRef.load()))
        client.readTimeout = Some(Duration.second * 2)
        client.connect(timeout: Some(Duration.second * 3))
        let buf = Array<Byte>(64, repeat: 0u8)
        @Expect(client.read(buf) == 5)
        @Expect(String.fromUtf8(buf[0..5]) == "hello")
        @Expect(client.read(buf) == 0)
        @Expect(client.write([9u8, 9u8, 9u8]) == ())
        client.close()
        done.waitUntilZero()
        serverTask.get()
    }

    @TestCase
    func case_bare_rst(): Unit {
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let rstArmed = AtomicBool(false)
        let serverTask = spawn {
            var peer = RawSocket(SocketDomain.IPV4, SocketType.STREAM, ProtocolType.TCP)
            try {
                peer.bind(makeV4Addr(0, 127, 0, 0, 1))
                portRef.store(Int64(portFromRaw(peer.localAddress)))
                ready.dec()
                peer.listen(5)
                let conn = peer.accept(timeout: Some(Duration.second * 5))
                rstArmed.store(armLinger0(conn))
                conn.close()
            } finally {
                peer.close()
                done.dec()
            }
        }
        ready.waitUntilZero()
        let client = TcpSocket("127.0.0.1", UInt16(portRef.load()))
        client.readTimeout = Some(Duration.second * 2)
        client.connect(timeout: Some(Duration.second * 3))
        sleep(Duration.millisecond * 200)
        let buf = Array<Byte>(64, repeat: 0u8)
        if (rstArmed.load()) {
            var readErr = false
            try {
                let _ = client.read(buf)
            } catch (e: SocketException) {
                readErr = true
            }
            @Expect(readErr)
            var writeErr = false
            try {
                client.write([1u8])
            } catch (e: SocketException) {
                writeErr = true
            }
            @Expect(writeErr)
        }
        client.close()
        done.waitUntilZero()
        serverTask.get()
    }

    @TestCase
    func case_fragmented_peer_writes(): Unit {
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let serverTask = spawn {
            var peer = RawSocket(SocketDomain.IPV4, SocketType.STREAM, ProtocolType.TCP)
            try {
                peer.bind(makeV4Addr(0, 127, 0, 0, 1))
                portRef.store(Int64(portFromRaw(peer.localAddress)))
                ready.dec()
                peer.listen(5)
                let conn = peer.accept(timeout: Some(Duration.second * 5))
                for (ch in [97u8, 98u8, 99u8]) {
                    conn.send([ch], 0)
                    sleep(Duration.millisecond * 100)
                }
                sleep(Duration.millisecond * 300)
                conn.close()
            } finally {
                peer.close()
                done.dec()
            }
        }
        ready.waitUntilZero()
        let client = TcpSocket("127.0.0.1", UInt16(portRef.load()))
        client.readTimeout = Some(Duration.second * 2)
        client.connect(timeout: Some(Duration.second * 3))
        var acc = Array<Byte>(16, repeat: 0u8)
        var total: Int64 = 0
        while (total < 3) {
            let n = client.read(acc[total..16])
            if (n <= 0) { break }
            total += n
        }
        @Expect(total == 3)
        @Expect(String.fromUtf8(acc[0..3]) == "abc")
        client.close()
        done.waitUntilZero()
        serverTask.get()
    }
}
