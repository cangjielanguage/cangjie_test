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
import std.time.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

func checksum(b: Array<Byte>, n: Int64): Int64 {
    var s: Int64 = 0
    for (i in 0..n) { s += Int64(b[i]) }
    return s % 65536
}

func makeBuf(n: Int64, ph: Int64): Array<Byte> {
    let b = Array<Byte>(n, repeat: 0u8)
    for (i in 0..n) { b[i] = Byte((i * 7 + ph * 13 + 0x5A) % 256) }
    return b
}

func num(s: String): Int64 {
    var v: Int64 = 0
    for (i in 0..s.size) {
        let c = s[i]
        if (c >= Byte(48) && c <= Byte(57)) {
            v = v * 10 + Int64(c - Byte(48))
        }
    }
    return v
}

func strip1(s: String): String {
    return s[1..s.size]
}

func runScenario(line: String, li: Int64, ph0: Int64, out: ArrayList<String>): Unit {
    let isTcp = line.startsWith("T ")
    let opstr = line[2..line.size]
    let ops = opstr.split(";")
    var ph: Int64 = ph0
    if (isTcp) {
        let server = TcpServerSocket(bindAt: 0)
        server.bind()
        let sport = ((server.localAddress as IPSocketAddress).getOrThrow()).port
        let client = TcpSocket("127.0.0.1", sport)
        client.connect()
        let accepted = server.accept(timeout: Some(Duration.second * 3))
        var step: Int64 = 0
        for (oi in 0..ops.size) {
            step += 1
            let op = ops[oi]
            if (op.startsWith("W")) {
                let n = num(strip1(op))
                ph += 1
                client.write(makeBuf(n, ph))
                out.add("SCEN${li} T ${step} WOK")
            } else {
                let parts = strip1(op).split(",")
                let want = num(parts[0])
                let ms = num(parts[1])
                accepted.readTimeout = Some(Duration.millisecond * ms)
                var total: Int64 = 0
                var csumAcc: Int64 = 0
                var verdict = "OK"
                while (total < want) {
                    let buf = Array<Byte>(64, repeat: 0u8)
                    try {
                        let got = accepted.read(buf)
                        if (got == 0) { verdict = "EOF0"; break }
                        let use = if (total + Int64(got) > want) { want - total } else { Int64(got) }
                        csumAcc = (csumAcc + checksum(buf, use)) % 65536
                        total += Int64(got)
                    } catch (e: SocketTimeoutException) {
                        verdict = "TIMEOUT"
                        break
                    } catch (e: Exception) {
                        verdict = "IO"
                        break
                    }
                }
                if (verdict == "OK" && total > want) { total = want }
                out.add("SCEN${li} T ${step} ${verdict} total=${total} csum=${csumAcc}")
            }
        }
        client.close()
        accepted.close()
        server.close()
        out.add("SCEN${li} END")
    } else {
        let sender = UdpSocket(bindAt: 0)
        sender.bind()
        let recv = UdpSocket(bindAt: 0)
        recv.bind()
        let rport = ((recv.localAddress as IPSocketAddress).getOrThrow()).port
        let dst = IPSocketAddress(IPv4Address.parse("127.0.0.1"), rport)
        var step: Int64 = 0
        for (oi in 0..ops.size) {
            step += 1
            let op = ops[oi]
            if (op.startsWith("S")) {
                let n = num(strip1(op))
                ph += 1
                sender.sendTo(dst, makeBuf(n, ph))
                out.add("SCEN${li} U ${step} SOK")
            } else {
                let parts = strip1(op).split(",")
                let ms = num(parts[1])
                recv.receiveTimeout = Some(Duration.millisecond * ms)
                try {
                    let buf = Array<Byte>(2048, repeat: 0u8)
                    let (_, n) = recv.receiveFrom(buf)
                    let csumAcc = checksum(buf, Int64(n))
                    out.add("SCEN${li} U ${step} OK total=${n} csum=${csumAcc}")
                } catch (e: SocketTimeoutException) {
                    out.add("SCEN${li} U ${step} TIMEOUT total=0 csum=0")
                } catch (e: Exception) {
                    out.add("SCEN${li} U ${step} IO total=0 csum=0")
                }
            }
        }
        sender.close()
        recv.close()
        out.add("SCEN${li} END")
    }
}

func expect(out: ArrayList<String>, expected: Array<String>, tag: String): Bool {
    if (out.size != expected.size) {
        println("[${tag}] observation count ${out.size} != expected ${expected.size}")
        return false
    }
    for (i in 0..expected.size) {
        if (out[i] != expected[i]) {
            println("[${tag}] line ${i}: got '${out[i]}' want '${expected[i]}'")
            return false
        }
    }
    return true
}

@Test
public class Test_DiffScenariosPorted {

    @TestCase
    func case_diff_tcp_slice(): Unit {
        let scenarios = [
            "T R64,100;R1,300;R1,200;W5328;W236;W686;R1024,100;R5226,300",
            "T R1,300;R1,300;R1,100;W2953;W7317;W6835;W6243;R23348,300",
            "T R64,300;W1632;W3573;R5205,200;W8147;R8147,300",
            "T R1,200;R1,300;R1,100;R1,100;W2506;R2506,300"
        ]
        let exp0 = [
            "SCEN0 T 1 TIMEOUT total=0 csum=0",
            "SCEN0 T 2 TIMEOUT total=0 csum=0",
            "SCEN0 T 3 TIMEOUT total=0 csum=0",
            "SCEN0 T 4 WOK",
            "SCEN0 T 5 WOK",
            "SCEN0 T 6 WOK",
            "SCEN0 T 7 OK total=1024 csum=65024",
            "SCEN0 T 8 OK total=5226 csum=12737",
            "SCEN0 END"
        ]
        let exp7 = [
            "SCEN7 T 1 TIMEOUT total=0 csum=0",
            "SCEN7 T 2 TIMEOUT total=0 csum=0",
            "SCEN7 T 3 TIMEOUT total=0 csum=0",
            "SCEN7 T 4 WOK",
            "SCEN7 T 5 WOK",
            "SCEN7 T 6 WOK",
            "SCEN7 T 7 WOK",
            "SCEN7 T 8 OK total=23348 csum=27768",
            "SCEN7 END"
        ]
        let exp23 = [
            "SCEN23 T 1 TIMEOUT total=0 csum=0",
            "SCEN23 T 2 WOK",
            "SCEN23 T 3 WOK",
            "SCEN23 T 4 OK total=5205 csum=6637",
            "SCEN23 T 5 WOK",
            "SCEN23 T 6 OK total=8147 csum=55725",
            "SCEN23 END"
        ]
        let exp90 = [
            "SCEN90 T 1 TIMEOUT total=0 csum=0",
            "SCEN90 T 2 TIMEOUT total=0 csum=0",
            "SCEN90 T 3 TIMEOUT total=0 csum=0",
            "SCEN90 T 4 TIMEOUT total=0 csum=0",
            "SCEN90 T 5 WOK",
            "SCEN90 T 6 OK total=2506 csum=58523",
            "SCEN90 END"
        ]
        var allOk = true
        let phOff = [0, 23, 91, 317]
        let idx = [0, 7, 23, 90]
        for (k in 0..scenarios.size) {
            let out = ArrayList<String>()
            runScenario(scenarios[k], Int64(idx[k]), phOff[k], out)
            let exp = if (k == 0) { exp0 } else if (k == 1) { exp7 } else if (k == 2) { exp23 } else { exp90 }
            let tag = "SCEN${idx[k]}"
            if (!expect(out, exp, tag)) {
                allOk = false
            }
        }
        @Expect(allOk)
    }

    @TestCase
    func case_diff_udp_slice(): Unit {
        let scenarios = [
            "U S72;Q0,300;S1160;Q0,200;S229;Q0,300;S1030;Q0,200;S182;Q0,300;S109;Q0,300;S371;Q0,100",
            "U S517;Q0,300;S557;Q0,100;S485;Q0,100;S1113;Q0,300;S1270;Q0,300"
        ]
        let exp120 = [
            "SCEN120 U 1 SOK",
            "SCEN120 U 2 OK total=72 csum=9308",
            "SCEN120 U 3 SOK",
            "SCEN120 U 4 OK total=1160 csum=17444",
            "SCEN120 U 5 SOK",
            "SCEN120 U 6 OK total=229 csum=29419",
            "SCEN120 U 7 SOK",
            "SCEN120 U 8 OK total=1030 csum=349",
            "SCEN120 U 9 SOK",
            "SCEN120 U 10 OK total=182 csum=23091",
            "SCEN120 U 11 SOK",
            "SCEN120 U 12 OK total=109 csum=13738",
            "SCEN120 U 13 SOK",
            "SCEN120 U 14 OK total=371 csum=47580",
            "SCEN120 END"
        ]
        let exp179 = [
            "SCEN179 U 1 SOK",
            "SCEN179 U 2 OK total=517 csum=719",
            "SCEN179 U 3 SOK",
            "SCEN179 U 4 OK total=557 csum=6188",
            "SCEN179 U 5 SOK",
            "SCEN179 U 6 OK total=485 csum=62337",
            "SCEN179 U 7 SOK",
            "SCEN179 U 8 OK total=1113 csum=10640",
            "SCEN179 U 9 SOK",
            "SCEN179 U 10 OK total=1270 csum=30183",
            "SCEN179 END"
        ]
        var allOk = true
        let phOff = [432, 774]
        let idx = [120, 179]
        for (k in 0..scenarios.size) {
            let out = ArrayList<String>()
            runScenario(scenarios[k], Int64(idx[k]), phOff[k], out)
            let exp = if (k == 0) { exp120 } else { exp179 }
            let tag = "SCEN${idx[k]}"
            if (!expect(out, exp, tag)) {
                allOk = false
            }
        }
        @Expect(allOk)
    }
}
