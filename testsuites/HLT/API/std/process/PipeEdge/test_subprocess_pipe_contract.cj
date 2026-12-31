/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args

import std.process.*
import std.io.*
import std.fs.*
import std.env.*
import std.sync.*
import std.time.*
import std.collection.*


func tLine(name: String, line: String) {
    let p = "${getTempDirectory().join("cjhunt_sppc_${name}.log")}"
    let f = File(p, Append)
    f.write("${line}\n".toArray())
    f.close()
}

func childReadLen() {
    let sin = getStdIn()
    var total: Int64 = 0
    let start = DateTime.now()
    while (total < 131072) {
        let buf = Array<Byte>(4096, repeat: 0)
        let k = sin.read(buf)
        if (k == 0) {
            break
        }
        if (k > 0) {
            total += k
        }
    }
    let el = (DateTime.now() - start).toMilliseconds()
    tLine("receipt", "child-exit total=${total} elapsed-ms=${el}")
}

func childWrite128k() {
    let out = getStdOut()
    var i = 0
    while (i < 32) {
        out.write(Array<Byte>(4096, repeat: UInt8(65 + (i % 26))))
        out.flush()
        i += 1
    }
}

func childDual() {
    let out = getStdOut()
    let err = getStdErr()
    var i = 0
    while (i < 20) {
        out.write(Array<Byte>(1024, repeat: UInt8(83)))
        out.flush()
        err.write(Array<Byte>(1024, repeat: UInt8(69)))
        err.flush()
        i += 1
    }
}

func childSleep() {
    sleep(Duration.second * 6)
}

func waitQuiet(sub: SubProcess, sec: Int64): String {
    try {
        let st = sub.wait(timeout: Duration.second * sec)
        return "EXITED(${st})"
    } catch (e: Exception) {
        return "TIMEOUT-THROWN"
    }
}

func receiptText(): String {
    let p = "${getTempDirectory().join("cjhunt_sppc_receipt.log")}"
    if (!exists(p)) {
        return "NONE"
    }
    let f = File(p, OpenMode.Read)
    var acc = ArrayList<Byte>()
    while (true) {
        let buf = Array<Byte>(512, repeat: 0)
        let k = f.read(buf)
        if (k == 0) {
            break
        }
        for (i in 0..k) {
            acc.add(buf[i])
        }
    }
    f.close()
    String.fromUtf8(acc.toArray())
}

func clearReceipt() {
    let _ = removeIfExists("${getTempDirectory().join("cjhunt_sppc_receipt.log")}")
}

func drainAll(s: InputStream, deadline: DateTime): Int64 {
    var total: Int64 = 0
    while (DateTime.now() < deadline) {
        let buf = Array<Byte>(8192, repeat: 0)
        let k = s.read(buf)
        if (k == 0) {
            return total
        }
        if (k > 0) {
            total += k
        }
    }
    -1
}

class BoxI64 {
    var v: Int64 = -1
}

var failures = 0

func check(name: String, ok: Bool, detail: String): Unit {
    if (ok) {
        println("PASS ${name} ${detail}")
    } else {
        println("FAIL ${name} ${detail}")
        failures += 1
    }
}

main(): Int64 {
    let argv = getCommandLine()
    if (argv.size > 1) {
        if (argv[1] == "--child-readlen") {
            childReadLen()
            return 0
        }
        if (argv[1] == "--child-write128k") {
            childWrite128k()
            return 0
        }
        if (argv[1] == "--child-dual") {
            childDual()
            return 0
        }
        if (argv[1] == "--child-sleep") {
            childSleep()
            return 0
        }
    }
    let self = argv[0]

    let payloadPath = "${getTempDirectory().join("cjhunt_sppc_payload.bin")}"
    let pw = File(payloadPath, OpenMode.Write)
    var bi = 0
    while (bi < 32) {
        pw.write(Array<Byte>(4096, repeat: UInt8(48 + (bi % 10))))
        bi += 1
    }
    pw.close()
    let deadline = DateTime.now() + Duration.second * 40

    clearReceipt()
    let f1 = File(payloadPath, OpenMode.Read)
    let s1 = launch(self, ["--child-readlen"], stdIn: ProcessRedirect.FromFile(f1),
        stdOut: ProcessRedirect.Discard, stdErr: ProcessRedirect.Discard)
    let w1 = waitQuiet(s1, 15)
    f1.close()
    let r1 = receiptText()
    check("gp1-fromfile-stdin-receipt", w1.startsWith("EXITED") && r1.contains("total=131072"),
        "wait=${w1} receipt=[${r1}]")

    let s2 = launch(self, ["--child-write128k"], stdIn: ProcessRedirect.Discard,
        stdOut: ProcessRedirect.Pipe, stdErr: ProcessRedirect.Discard)
    let got2 = BoxI64()
    let d2 = AtomicInt64(0)
    spawn {
        got2.v = drainAll(s2.stdOutPipe, deadline)
        d2.fetchAdd(1)
    }
    while (d2.load() == 0 && DateTime.now() < deadline) {
        sleep(Duration.millisecond * 30)
    }
    let w2 = waitQuiet(s2, 10)
    check("gp2-stdout-pipe-drain-128k", d2.load() == 1 && got2.v == 131072 && w2.startsWith("EXITED"),
        "got=${got2.v} wait=${w2}")

    let s3 = launch(self, ["--child-dual"], stdIn: ProcessRedirect.Discard,
        stdOut: ProcessRedirect.Pipe, stdErr: ProcessRedirect.Pipe)
    let gotOut = BoxI64()
    let gotErr = BoxI64()
    let dOut = AtomicInt64(0)
    let dErr = AtomicInt64(0)
    spawn {
        gotOut.v = drainAll(s3.stdOutPipe, deadline)
        dOut.fetchAdd(1)
    }
    spawn {
        gotErr.v = drainAll(s3.stdErrPipe, deadline)
        dErr.fetchAdd(1)
    }
    while ((dOut.load() == 0 || dErr.load() == 0) && DateTime.now() < deadline) {
        sleep(Duration.millisecond * 30)
    }
    let w3 = waitQuiet(s3, 10)
    check("gp3-dual-pipe-interleave", dOut.load() == 1 && dErr.load() == 1 && gotOut.v == 20480 && gotErr.v == 20480,
        "out=${gotOut.v} err=${gotErr.v} wait=${w3}")

    let s4 = launch(self, ["--child-sleep"], stdIn: ProcessRedirect.Discard,
        stdOut: ProcessRedirect.Discard, stdErr: ProcessRedirect.Discard)
    let w4 = waitQuiet(s4, 2)
    check("gp4-wait-timeout-throws", w4 == "TIMEOUT-THROWN", "wait(2s) on 6s-child => ${w4}")

    clearReceipt()
    let s5 = launch(self, ["--child-readlen"], stdIn: ProcessRedirect.Pipe,
        stdOut: ProcessRedirect.Discard, stdErr: ProcessRedirect.Discard)
    let sinW = s5.stdInPipe
    let t0 = DateTime.now()
    var wi = 0
    while (wi < 32) {
        sinW.write(Array<Byte>(4096, repeat: UInt8(48 + (wi % 10))))
        sinW.flush()
        wi += 1
    }
    let writeMs = (DateTime.now() - t0).toMilliseconds()
    let waitDeadline = DateTime.now() + Duration.second * 8
    var receiptOk = false
    var receiptSeen = "NONE"
    while (DateTime.now() < waitDeadline) {
        let rt = receiptText()
        if (rt.contains("total=131072")) {
            receiptOk = true
            receiptSeen = rt
            break
        }
        sleep(Duration.millisecond * 100)
    }
    let w5 = waitQuiet(s5, 2)
    check("rp1-stdin-pipe-receipt-within-8s", receiptOk,
        "parentWrite=${writeMs}ms receipt=[${receiptSeen}] lastWait=${w5} (oracle: ms-scale like gp1; issue 30)")

    let _ = removeIfExists("${getTempDirectory().join("cjhunt_sppc_ps_receipt.txt")}")
    let psScript =
        "$s=[Console]::OpenStandardInput(); $buf=New-Object byte[] 4096; $t=0; " +
        "while(($n=$s.Read($buf,0,4096)) -gt 0){$t+=$n}; " +
        "[IO.File]::WriteAllText($env:TEMP+'\\cjhunt_sppc_ps_receipt.txt', \"bytes=$t\")"
    let s6 = launch("powershell", ["-NoProfile", "-Command", psScript],
        stdIn: ProcessRedirect.Pipe, stdOut: ProcessRedirect.Discard, stdErr: ProcessRedirect.Discard)
    let sinW6 = s6.stdInPipe
    let t6 = DateTime.now()
    var w6 = 0
    while (w6 < 32) {
        sinW6.write(Array<Byte>(4096, repeat: UInt8(48 + (w6 % 10))))
        sinW6.flush()
        w6 += 1
    }
    let writeMs6 = (DateTime.now() - t6).toMilliseconds()
    let psDeadline = DateTime.now() + Duration.second * 10
    var psOk = false
    var psSeen = "NONE"
    while (DateTime.now() < psDeadline) {
        let rp = "${getTempDirectory().join("cjhunt_sppc_ps_receipt.txt")}"
        if (exists(rp)) {
            let rf = File(rp, OpenMode.Read)
            var acc = ArrayList<Byte>()
            while (true) {
                let buf = Array<Byte>(256, repeat: 0)
                let k = rf.read(buf)
                if (k == 0) {
                    break
                }
                for (i in 0..k) {
                    acc.add(buf[i])
                }
            }
            rf.close()
            psSeen = String.fromUtf8(acc.toArray())
            if (psSeen.contains("bytes=131072")) {
                psOk = true
            }
            break
        }
        sleep(Duration.millisecond * 100)
    }
    let w6q = waitQuiet(s6, 2)
    check("rp2-stdin-write-fake-completion-cross-runtime", psOk,
        "parentWrite=${writeMs6}ms psReceipt=[${psSeen}] lastWait=${w6q} (issue 34: write must deliver to the OS pipe)")

    let _ = removeIfExists("${getTempDirectory().join("cjhunt_sppc_ps_receipt.txt")}")

    let _ = removeIfExists(payloadPath)
    println("failures=${failures}")
    return failures
}
