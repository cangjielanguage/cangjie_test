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

func saPort(sa: SocketAddress): UInt16 {
    return (sa as IPSocketAddress).getOrThrow().port
}

func rawV4Fam(fam: Int64, port: UInt16, a: (Byte, Byte, Byte, Byte)): RawAddress {
    let b = Array<Byte>(16, repeat: 0)
    setFamBytes(b, fam, 16)
    b[2] = Byte(port >> 8)
    b[3] = Byte(port & 0xFF)
    b[4] = a[0]
    b[5] = a[1]
    b[6] = a[2]
    b[7] = a[3]
    return RawAddress(b)
}

func rawV6Fam(fam: Int64, port: UInt16, a: Array<Byte>): RawAddress {
    let b = Array<Byte>(28, repeat: 0)
    setFamBytes(b, fam, 28)
    b[2] = Byte(port >> 8)
    b[3] = Byte(port & 0xFF)
    for (i in 0..a.size) { b[8 + i] = a[i] }
    return RawAddress(b)
}

func obs(op: () -> Unit): String {
    try {
        op()
        return "OK"
    } catch (e: Exception) {
        return "EX"
    }
}

@When[os == "Windows"]
func isWindows(): Bool {
    return true
}

@When[os != "Windows"]
func isWindows(): Bool {
    return false
}

// The numeric AF_INET6 value differs per platform: 23 on Windows, 10 on
// Linux, 30 on macOS. RawAddress family fields must use the platform value.
@When[os == "Windows"]
func famInet6(): Int64 {
    return 23
}

@When[os == "Linux"]
func famInet6(): Int64 {
    return 10
}

@When[os != "Windows" && os != "Linux"]
func famInet6(): Int64 {
    return 30
}

// Expected outcome of connect() to 0.0.0.0 (OS-judged edge address):
// Windows rejects it (WSAEADDRNOTAVAIL), Linux maps it to loopback and
// completes the connect, macOS leaves it to the OS (accept either).
@When[os == "Windows"]
func zeroAddrOutcome(): String {
    return "REJECT"
}

@When[os == "Linux"]
func zeroAddrOutcome(): String {
    return "OK"
}

@When[os != "Windows" && os != "Linux"]
func zeroAddrOutcome(): String {
    return "ANY"
}

// The sockaddr family field layout differs per platform:
// Windows/Linux use a 2-byte little-endian sa_family at offset 0;
// macOS (BSD) has a 1-byte sa_len at offset 0 and the 1-byte sa_family
// at offset 1. RawAddress bytes are passed through to the OS as-is, so
// the builder must follow the platform layout.
@When[os == "macOS"]
func setFamBytes(b: Array<Byte>, fam: Int64, totalLen: Int64): Unit {
    b[0] = Byte(totalLen & 0xFF)
    b[1] = Byte(fam & 0xFF)
}

@When[os != "macOS"]
func setFamBytes(b: Array<Byte>, fam: Int64, totalLen: Int64): Unit {
    b[0] = Byte(fam & 0xFF)
    b[1] = Byte((fam >> 8) & 0xFF)
}

// Expected outcome of connect() with a non-matching family value on an
// AF_INET socket: Windows/Linux validate the sockaddr family and reject
// it, macOS connect() ignores the family field (OS-judged).
@When[os == "macOS"]
func otherFamOutcome(): String {
    return "ANY"
}

@When[os != "macOS"]
func otherFamOutcome(): String {
    return "REJECT"
}

// Whether the bogus-family connect loop is strictly judged: macOS accepts
// any family value on connect, so the loop is informational there.
@When[os == "macOS"]
func famLoopJudged(): Bool {
    return false
}

@When[os != "macOS"]
func famLoopJudged(): Bool {
    return true
}

// Outcome of connecting to a 127/8 address other than 127.0.0.1: Windows
// and Linux treat the whole 127/8 as loopback-reachable, macOS only
// routes 127.0.0.1, so the connect cannot complete (rejected or timeout).
@When[os == "macOS"]
func loopbackAliasOutcome(): String {
    return "EX"
}

@When[os != "macOS"]
func loopbackAliasOutcome(): String {
    return "OK"
}

@Test
public class Test_RawBytesPorted {

    @TestCase
    func case_v4_family_whitelist(): Unit {
    if (!rawStreamAvailable()) { return }
        let server = TcpServerSocket(bindAt: 0)
        server.bind()
        let port = saPort(server.localAddress)
        let s2 = RawSocket(SocketDomain.IPV4, SocketType.STREAM, ProtocolType.TCP)
        @Expect(obs({ => s2.connect(rawV4Fam(2, port, (Byte(127), Byte(0), Byte(0), Byte(1))), timeout: Some(Duration.second * 2)) }) == "OK")
        s2.close()
        let s23 = RawSocket(SocketDomain.IPV4, SocketType.STREAM, ProtocolType.TCP)
        var osRejected = false
        var osMsg = ""
        try {
            s23.connect(rawV4Fam(famInet6(), port, (Byte(127), Byte(0), Byte(0), Byte(1))), timeout: Some(Duration.second * 2))
        } catch (e: Exception) {
            osRejected = true
            osMsg = "${e}"
        }
        let famWant = otherFamOutcome()
        @Expect(famWant == "ANY" || (famWant == "REJECT") == osRejected)
        @Expect(!isWindows() || osMsg.contains("10047"))
        s23.close()
        let fams = [0, 1, 3, 255]
        for (f in fams) {
            let s = RawSocket(SocketDomain.IPV4, SocketType.STREAM, ProtocolType.TCP)
            var fastRejected = false
            var fastMsg = ""
            try {
                s.connect(rawV4Fam(f, port, (Byte(127), Byte(0), Byte(0), Byte(1))), timeout: Some(Duration.second * 2))
            } catch (e: Exception) {
                fastRejected = true
                fastMsg = "${e}"
            }
            if (famLoopJudged()) {
                @Expect(fastRejected || (f == 0 && !isWindows()))
                @Expect(!isWindows() || fastMsg.contains("unsupported address family"))
            }
            s.close()
        }
        server.close()
    }

    @TestCase
    func case_v6_family_asymmetry(): Unit {
    if (!rawStreamAvailable()) { return }
        let loop16 = Array<Byte>(16, repeat: 0u8)
        loop16[15] = 1 // ::1
        let s23 = RawSocket(SocketDomain.IPV6, SocketType.STREAM, ProtocolType.TCP)
        @Expect(obs({ => s23.bind(rawV6Fam(famInet6(), 0, loop16)) }) == "OK")
        s23.close()
        let s2 = RawSocket(SocketDomain.IPV6, SocketType.STREAM, ProtocolType.TCP)
        var osRejected = false
        var osMsg = ""
        try {
            s2.bind(rawV6Fam(2, 0, loop16))
        } catch (e: Exception) {
            osRejected = true
            osMsg = "${e}"
        }
        @Expect(osRejected)
        @Expect(!isWindows() || osMsg.contains("10047"))
        s2.close()
    }

    @TestCase
    func case_addr_edges_os_judged(): Unit {
    if (!rawStreamAvailable()) { return }
        let server = TcpServerSocket(bindAt: 0)
        server.bind()
        let port = saPort(server.localAddress)
        let badAddrs = [
            (Byte(0), Byte(0), Byte(0), Byte(0)),
            (Byte(255), Byte(255), Byte(255), Byte(255))
        ]
        var idx = 0
        for (a in badAddrs) {
            let s = RawSocket(SocketDomain.IPV4, SocketType.STREAM, ProtocolType.TCP)
            var rejected = false
            var rmsg = ""
            try {
                s.connect(rawV4Fam(2, port, a), timeout: Some(Duration.second * 2))
            } catch (e: Exception) {
                rejected = true
                rmsg = "${e}"
            }
            if (idx == 0) {
                let want = zeroAddrOutcome()
                @Expect(want == "ANY" || (want == "REJECT") == rejected)
                @Expect(!isWindows() || rmsg.contains("10049"))
            } else {
                @Expect(rejected)
                @Expect(!isWindows() || rmsg.contains("10049"))
            }
            idx += 1
            s.close()
        }
        let s = RawSocket(SocketDomain.IPV4, SocketType.STREAM, ProtocolType.TCP)
        let aliasWant = loopbackAliasOutcome()
        @Expect(obs({ => s.connect(rawV4Fam(2, port, (Byte(127), Byte(255), Byte(255), Byte(254))), timeout: Some(Duration.second * 2)) }) == aliasWant)
        s.close()
        server.close()
    }
}
