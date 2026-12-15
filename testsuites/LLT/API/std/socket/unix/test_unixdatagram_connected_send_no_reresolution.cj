/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args
// EXEC: rm -rf /tmp/testunixdatagram_reres_a
// EXEC: rm -rf /tmp/testunixdatagram_reres_b

/*
 * Test description: a connected UnixDatagramSocket.send() must deliver the
 * datagram strictly to the peer pinned by connect(2) and must never
 * re-resolve the remote path (issue 1505, cz-162).
 *
 * Defect: on non-macOS platforms send() delegated to sendTo(remoteAddress),
 * i.e. every send built a sockaddr from the stored path and called
 * sendto(2). sendto(2) resolves the filesystem path again: after the
 * original peer endpoint is unlinked and another socket re-binds the same
 * path, the datagram is delivered to the re-bound (foreign) socket instead
 * of the pinned peer -- a peer hijack. macOS already used the unaddressed
 * write (send(2) semantics) and was not affected.
 *
 * Fix: send() now uses the unaddressed write on all POSIX platforms; the
 * kernel delivers it strictly to the peer pinned by connect(2), and an
 * error is reported when the pinned peer is gone.
 */

import std.unittest.*
import std.unittest.testmacro.*
import std.net.*
import std.time.*
import std.sync.*
import std.fs.*
import std.posix.*

@When[os == "Windows"]
foreign func _unlink(filename: CPointer<Byte>): Int32

@When[os == "Windows"]
func unlink(filename: String): Int32 {
    _unlink(filename.toArray())
}

const SVC_PATH = "/tmp/testunixdatagram_reres_a"
const VIC_PATH = "/tmp/testunixdatagram_reres_b"

@Test
class UnixDatagramConnectedSendTest {
    /*
     * Control: connected send()/receiveFrom() deliver data normally while the
     * peer path still names the pinned peer.
     */
    @TestCase
    func testConnectedSendNormalDelivery(): Unit {
        unlink(SVC_PATH)
        unlink(VIC_PATH)
        let svc = UnixDatagramSocket(bindAt: SVC_PATH)
        svc.bind()
        svc.receiveTimeout = Duration.second * 3
        let vic = UnixDatagramSocket(bindAt: VIC_PATH)
        vic.bind()
        vic.connect(SVC_PATH)
        vic.send(Array<Byte>(8, repeat: 0x41))
        let (_, n) = svc.receiveFrom(Array<Byte>(64, repeat: 0))
        @Expect(n, 8)
        vic.close()
        svc.close()
        unlink(SVC_PATH)
        unlink(VIC_PATH)
    }

    /*
     * Security invariant: only the peer pinned by connect() may receive what
     * connected send() transmits. Unlinking the peer path and re-binding a
     * foreign socket there must NOT retarget the datagram; the pinned peer
     * (still alive, just unlinked) must still receive it.
     */
    @TestCase
    func testConnectedSendDoesNotReResolvePeerPath(): Unit {
        unlink(SVC_PATH)
        unlink(VIC_PATH)
        let svc = UnixDatagramSocket(bindAt: SVC_PATH)
        svc.bind()
        svc.receiveTimeout = Duration.second * 3
        let vic = UnixDatagramSocket(bindAt: VIC_PATH)
        vic.bind()
        vic.connect(SVC_PATH)

        // Attacker: unlink the service path and re-bind a foreign socket.
        @Expect(unlink(SVC_PATH) == 0, true)
        let hijack = UnixDatagramSocket(bindAt: SVC_PATH)
        hijack.bind()
        hijack.receiveTimeout = Duration.second * 2

        vic.send(Array<Byte>(8, repeat: 0x42))

        var svcGot = false
        var hijackGot = false
        try {
            let (_, n) = svc.receiveFrom(Array<Byte>(64, repeat: 0))
            svcGot = n == 8
        } catch (e: Exception) { }
        try {
            let (_, n) = hijack.receiveFrom(Array<Byte>(64, repeat: 0))
            hijackGot = n == 8
        } catch (e: Exception) { }
        @Expect(svcGot, true)
        @Expect(hijackGot, false)
        vic.close()
        svc.close()
        hijack.close()
        unlink(SVC_PATH)
        unlink(VIC_PATH)
    }

    /*
     * When the pinned peer exits (its socket is closed), connected send()
     * must report an error. Merely unlinking the peer path does NOT destroy
     * the pinned peer: the kernel pins the peer socket itself, so send()
     * still succeeds and must not fall back to path resolution.
     */
    @TestCase
    func testConnectedSendPeerGoneThrows(): Unit {
        unlink(SVC_PATH)
        unlink(VIC_PATH)
        let svc = UnixDatagramSocket(bindAt: SVC_PATH)
        svc.bind()
        let vic = UnixDatagramSocket(bindAt: VIC_PATH)
        vic.bind()
        vic.connect(SVC_PATH)
        svc.close()
        var threw = false
        try {
            // ECONNREFUSED of a closed unix datagram peer may be reported on
            // a subsequent send attempt rather than the first one.
            for (_ in 0..3) {
                vic.send(Array<Byte>(8, repeat: 0x43))
            }
        } catch (e: SocketException) {
            threw = true
        }
        @Expect(threw, true)
        vic.close()
        unlink(VIC_PATH)
    }

    /*
     * Unlinking the peer path while the peer socket is still alive does not
     * destroy the pinned peer: connected send() keeps delivering to it.
     */
    @TestCase
    func testConnectedSendSurvivesPeerPathUnlink(): Unit {
        unlink(SVC_PATH)
        unlink(VIC_PATH)
        let svc = UnixDatagramSocket(bindAt: SVC_PATH)
        svc.bind()
        svc.receiveTimeout = Duration.second * 3
        let vic = UnixDatagramSocket(bindAt: VIC_PATH)
        vic.bind()
        vic.connect(SVC_PATH)
        @Expect(unlink(SVC_PATH) == 0, true)
        vic.send(Array<Byte>(8, repeat: 0x45))
        let (_, n) = svc.receiveFrom(Array<Byte>(64, repeat: 0))
        @Expect(n, 8)
        vic.close()
        svc.close()
        unlink(VIC_PATH)
    }

    /*
     * send() without connect() must fail immediately.
     */
    @TestCase
    func testUnconnectedSendThrows(): Unit {
        unlink(SVC_PATH)
        let u = UnixDatagramSocket(bindAt: SVC_PATH)
        u.bind()
        @ExpectThrows[SocketException](u.send(Array<Byte>(8, repeat: 0x44)))
        u.close()
        unlink(SVC_PATH)
    }
}
