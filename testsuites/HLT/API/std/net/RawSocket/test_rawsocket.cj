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

foreign {
    func free(ptr: CPointer<Unit>): Unit
    func malloc(size: UIntNative): CPointer<Unit>
}

// RawSocket: TCP flow (bind/listen/accept/connect/send/receive),
// UDP sendTo/receiveFrom, raw socket options, timeout props.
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

@Test
public class Test_RawSocket {

    // Case 1: RawSocket TCP echo via raw sockaddr_in bytes.
    @TestCase
    func case_tcp_flow(): Unit {
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let serverMatch = AtomicBool(false)
        let serverLen = AtomicInt64(-1)
        let serverTask = spawn {
            let server = RawSocket(SocketDomain.IPV4, SocketType.STREAM, ProtocolType.TCP)
            try {
                server.bind(makeV4Addr(0, 127, 0, 0, 1))
                portRef.store(Int64(portFromRaw(server.localAddress)))
                ready.dec()
                server.listen(10)
                let conn = server.accept(timeout: Some(Duration.second * 5))
                let buf = Array<Byte>(64, repeat: 0)
                let n = conn.receive(buf, 0)
                serverLen.store(n)
                serverMatch.store(String.fromUtf8(buf[0..n]) == "raw tcp echo")
                conn.send(buf[0..n], 0)
                conn.close()
            } finally {
                server.close()
            }
            done.dec()
        }
        ready.waitUntilZero()
        let port = UInt16(portRef.load())
        @Expect(port > 0)

        let client = RawSocket(SocketDomain.IPV4, SocketType.STREAM, ProtocolType.TCP)
        client.readTimeout = Some(Duration.second * 5)
        client.writeTimeout = Some(Duration.second * 5)
        @Expect(client.readTimeout == Some(Duration.second * 5))
        client.connect(makeV4Addr(port, 127, 0, 0, 1), timeout: Some(Duration.second * 5))
        @Expect(portFromRaw(client.remoteAddress) == port)
        client.send("raw tcp echo".toArray(), 0)
        let rbuf = Array<Byte>(64, repeat: 0)
        let rn = client.receive(rbuf, 0)
        @Expect(String.fromUtf8(rbuf[0..rn]) == "raw tcp echo")
        client.close()
        done.waitUntilZero()
        serverTask.get()
        @Expect(serverLen.load() == 12)
        @Expect(serverMatch.load())
    }

    // Case 2: RawSocket UDP sendTo/receiveFrom with ephemeral port discovery.
    @TestCase
    func case_udp_flow(): Unit {
        let portRef = AtomicInt64(0)
        let ready = SyncCounter(1)
        let done = SyncCounter(1)
        let serverLen = AtomicInt64(-1)
        let serverMatch = AtomicBool(false)
        let serverTask = spawn {
            let server = RawSocket(SocketDomain.IPV4, SocketType.DATAGRAM, ProtocolType.UDP)
            try {
                server.bind(makeV4Addr(0, 127, 0, 0, 1))
                portRef.store(Int64(portFromRaw(server.localAddress)))
                ready.dec()
                let buf = Array<Byte>(32, repeat: 0)
                let (sender, n) = server.receiveFrom(buf, 0)
                serverLen.store(n)
                serverMatch.store(String.fromUtf8(buf[0..n]) == "raw udp")
                server.sendTo(sender, buf[0..n], 0)
            } finally {
                server.close()
            }
            done.dec()
        }
        ready.waitUntilZero()
        let port = UInt16(portRef.load())

        let client = RawSocket(SocketDomain.IPV4, SocketType.DATAGRAM, ProtocolType.UDP)
        client.readTimeout = Some(Duration.second * 3)
        client.sendTo(makeV4Addr(port, 127, 0, 0, 1), "raw udp".toArray(), 0)
        let rbuf = Array<Byte>(32, repeat: 0)
        let rn = client.receive(rbuf, 0)
        @Expect(String.fromUtf8(rbuf[0..rn]) == "raw udp")
        client.close()
        done.waitUntilZero()
        serverTask.get()
        @Expect(serverLen.load() == 7)
        @Expect(serverMatch.load())
    }

    // Case 3: RawSocket get/setSocketOption pointer variant with SO_RCVBUF.
    @TestCase
    func case_raw_options(): Unit {
        let sock = RawSocket(SocketDomain.IPV4, SocketType.DATAGRAM, ProtocolType.UDP)
        var afterSet: Int32 = -1
        unsafe {
            let valueBuffer = malloc(sizeOf<Int32>())
            CPointer<Int32>(valueBuffer).write(0, 65536)
            sock.setSocketOption(OptionLevel.SOCKET, OptionName.SO_RCVBUF,
                CPointer<Byte>(valueBuffer), Int32(sizeOf<Int32>()))
            free(valueBuffer)
        }
        unsafe {
            let valueBuffer = malloc(sizeOf<Int32>())
            let bytePtr = CPointer<Byte>(valueBuffer)
            let lenBuffer = malloc(sizeOf<Int32>())
            let lenPtr = CPointer<Int32>(lenBuffer)
            lenPtr.write(0, Int32(sizeOf<Int32>()))
            try {
                sock.getSocketOption(OptionLevel.SOCKET, OptionName.SO_RCVBUF, bytePtr, lenPtr)
                afterSet = CPointer<Int32>(valueBuffer).read()
            } finally {
                free(valueBuffer)
                free(lenBuffer)
            }
        }
        @Expect(afterSet > 0)
        sock.close()
    }

    // Case 4: deprecated localAddr/remoteAddr props still work on bound socket.
    @TestCase
    func case_deprecated_props(): Unit {
        let sock = RawSocket(SocketDomain.IPV4, SocketType.DATAGRAM, ProtocolType.UDP)
        sock.bind(makeV4Addr(0, 127, 0, 0, 1))
        let local = sock.localAddress
        @Expect(portFromRaw(local) > 0)
        let localDep = sock.localAddr
        @Expect(portFromRaw(localDep) == portFromRaw(local))
        sock.close()
    }
}
