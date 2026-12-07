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

func saPort(sa: SocketAddress): UInt16 {
    return (sa as IPSocketAddress).getOrThrow().port
}

@Test
public class Test_UdpConnectFilter {

    @TestCase
    func case_connect_filters_wrong_peer(): Unit {
        try (peerA = UdpSocket(bindAt: 0u16)) {
            peerA.bind()
            let aPort = saPort(peerA.localAddress)
            try (peerB = UdpSocket(bindAt: 0u16)) {
                peerB.bind()
                try (client = UdpSocket(bindAt: 0u16)) {
                    client.bind()
                    client.connect(IPSocketAddress("127.0.0.1", aPort))
                    let cPort = saPort(client.localAddress)
                    client.receiveTimeout = Some(Duration.millisecond * 500)
                    peerB.sendTo(IPSocketAddress("127.0.0.1", cPort), "fromB".toArray())
                    sleep(Duration.millisecond * 200)
                    var filtered = false
                    try {
                        let buf = Array<Byte>(16, repeat: 0u8)
                        let _ = client.receive(buf)
                    } catch (e: SocketTimeoutException) {
                        filtered = true
                    }
                    @Expect(filtered)
                    peerA.sendTo(IPSocketAddress("127.0.0.1", cPort), "fromA".toArray())
                    let buf = Array<Byte>(16, repeat: 0u8)
                    let n = client.receive(buf)
                    @Expect(n == 5)
                    @Expect(String.fromUtf8(buf[0..n]) == "fromA")
                    peerB.sendTo(IPSocketAddress("127.0.0.1", cPort), "fromB2".toArray())
                    sleep(Duration.millisecond * 200)
                    var rfFiltered = false
                    try {
                        let buf2 = Array<Byte>(16, repeat: 0u8)
                        let _ = client.receiveFrom(buf2)
                    } catch (e: SocketTimeoutException) {
                        rfFiltered = true
                    }
                    @Expect(rfFiltered)
                }
            }
        }
    }

    @TestCase
    func case_connected_sendto_third_party(): Unit {
        try (peer = UdpSocket(bindAt: 0u16)) {
            peer.bind()
            peer.receiveTimeout = Some(Duration.millisecond * 500)
            let peerPort = saPort(peer.localAddress)
            try (third = UdpSocket(bindAt: 0u16)) {
                third.bind()
                third.receiveTimeout = Some(Duration.millisecond * 500)
                let thirdPort = saPort(third.localAddress)
                try (client = UdpSocket(bindAt: 0u16)) {
                    client.bind()
                    client.connect(IPSocketAddress("127.0.0.1", peerPort))
                    let cPort = saPort(client.localAddress)
                    client.receiveTimeout = Some(Duration.millisecond * 500)

                    client.sendTo(IPSocketAddress("127.0.0.1", thirdPort), "to-third".toArray())
                    let buf = Array<Byte>(32, repeat: 0u8)
                    let r = third.receiveFrom(buf)
                    @Expect(r[1] == 8)
                    @Expect(String.fromUtf8(buf[0..8]) == "to-third")

                    @Expect(client.remoteAddress.isSome())
                    let ra = (client.remoteAddress.getOrThrow() as IPSocketAddress).getOrThrow()
                    @Expect(ra.port == peerPort)
                    client.send("to-peer-after".toArray())
                    let buf2 = Array<Byte>(32, repeat: 0u8)
                    let r2 = peer.receiveFrom(buf2)
                    @Expect(r2[1] == 13)
                    @Expect(String.fromUtf8(buf2[0..13]) == "to-peer-after")

                    third.sendTo(IPSocketAddress("127.0.0.1", cPort), "from-third".toArray())
                    sleep(Duration.millisecond * 200)
                    var filtered = false
                    try {
                        let buf3 = Array<Byte>(32, repeat: 0u8)
                        let _ = client.receive(buf3)
                    } catch (e: SocketTimeoutException) {
                        filtered = true
                    }
                    @Expect(filtered)
                }
            }
        }
    }
}
