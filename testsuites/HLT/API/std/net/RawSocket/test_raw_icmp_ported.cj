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

func icmpRawAvailable(): Bool {
    try {
        let c = RawSocket(SocketDomain.IPV4, SocketType.RAW, ProtocolType.ICMP)
        c.close()
        return true
    } catch (e: Exception) {
        println("SKIP: raw ICMP unavailable (privilege/sandbox)")
        return false
    }
}

func rawElevatedEnv(): Bool {
    try {
        let s = RawSocket(SocketDomain.IPV4, SocketType.RAW, ProtocolType.TCP)
        s.close()
        return true
    } catch (e: Exception) {
        return false
    }
}

func icmpTrunc(s: String, n: Int64): String {
    return if (s.size <= n) { s } else { s[0..n] }
}

@When[os == "Windows"]
func isWindows(): Bool {
    return true
}

@When[os != "Windows"]
func isWindows(): Bool {
    return false
}

func icmpChecksum(icmp: Array<Byte>): UInt16 {
    var sum: UInt32 = 0
    var i: Int64 = 0
    while (i + 1 < icmp.size) {
        sum += UInt32(icmp[i]) * 256 + UInt32(icmp[i + 1])
        i += 2
    }
    if (i < icmp.size) { sum += UInt32(icmp[i]) * 256 }
    while ((sum >> 16) != 0) {
        sum = (sum & 0xFFFF) + (sum >> 16)
    }
    return UInt16(0xFFFF - (sum & 0xFFFF))
}

func icmpAny(): RawAddress {
    let b = Array<Byte>(16, repeat: 0)
    b[0] = 2
    b[4] = 127
    b[7] = 1
    return RawAddress(b)
}

@Test
public class Test_RawIcmpPorted {

    @TestCase
    func case_raw_icmp_echo_roundtrip(): Unit {
    if (!icmpRawAvailable()) { return }
        let c = RawSocket(SocketDomain.IPV4, SocketType.RAW, ProtocolType.ICMP)
        let icmp = Array<Byte>(16, repeat: 0u8)
        icmp[0] = 8u8 // echo request
        icmp[6] = 0u8
        icmp[7] = 0x07u8 // seq 7
        var k = 8
        while (k < 16) { icmp[k] = 0xcau8; k += 1 }
        let ck = icmpChecksum(icmp)
        icmp[2] = Byte(ck >> 8)
        icmp[3] = Byte(ck & 0xFF)

        var sent = false
        var replyOk = false
        var detail = ""
        try {
            c.sendTo(icmpAny(), icmp, 0)
            sent = true
            c.readTimeout = Some(Duration.second * 2)
            // Linux delivers our own echo request back to the raw socket
            // before the kernel-generated reply; keep reading until an echo
            // reply (type 0) with our sequence number arrives.
            var tries = 0
            while (tries < 6 && !replyOk) {
                let out = Array<Byte>(128, repeat: 0u8)
                let (_, n) = c.receiveFrom(out, 0)
                tries += 1
                if (n < 28) {
                    detail = "short packet n=${n}"
                    break
                }
                let typ = out[20]
                let seqOk = out[26] == 0u8 && out[27] == 0x07u8
                if (typ != 0u8 || !seqOk) {
                    detail = "skip packet type=${typ} seq=${out[27]}"
                    continue
                }
                let srcOk = out[12] == 127u8 && out[15] == 1u8
                var payloadOk = true
                var pk = 28
                while (pk < n) {
                    if (out[pk] != 0xcau8) { payloadOk = false }
                    pk += 1
                }
                replyOk = srcOk && payloadOk
                detail = "n=${n} type=${typ} seq=${out[27]}"
            }
        } catch (e: Exception) {
            detail = "threw: ${icmpTrunc(e.message, 60)}"
        }
        c.close()
        @Expect(sent)
        @Expect(replyOk)
        if (!replyOk) {
            println("[icmp] detail=${detail}")
        }
    }

    @TestCase
    func case_raw_icmp_only_protocol_nonadmin(): Unit {
    if (!isWindows()) { println("SKIP: non-admin RAW protocol contract is Windows-specific"); return }
    if (rawElevatedEnv()) { println("SKIP: elevated env, non-admin contract N/A"); return }
        let icmp = RawSocket(SocketDomain.IPV4, SocketType.RAW, ProtocolType.ICMP)
        var icmpOk = false
        try {
            icmp.bind(icmpAny())
            icmpOk = true
        } catch (e: Exception) {
            println("[m1-icmp] threw: ${icmpTrunc(e.message, 55)}")
        }
        icmp.close()
        @Expect(icmpOk)

        var allDenied = true
        for (pt in [ProtocolType.TCP, ProtocolType.UDP, ProtocolType.IPV4, ProtocolType.RAW]) {
            try {
                let s = RawSocket(SocketDomain.IPV4, SocketType.RAW, pt)
                s.bind(icmpAny())
                s.close()
                allDenied = false
                println("[m1] RAW+${pt} unexpectedly allowed")
            } catch (e: SocketException) {
                if (!e.message.contains("10013")) { allDenied = false }
            } catch (e: Exception) {
                allDenied = false
            }
        }
        @Expect(allDenied)
    }
}
