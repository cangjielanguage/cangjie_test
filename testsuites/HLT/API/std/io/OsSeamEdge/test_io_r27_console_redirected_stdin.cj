/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args

import std.env.*
import std.process.*
import std.io.*
import std.fs.*
import std.sync.*
import std.time.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

func cjrTrace(tag: String, line: String) {
    let f = File("${getTempDirectory().join("cjhunt_hlt_cb_${tag}.log")}", Append)
    f.write("${line}\n".toArray())
    f.close()
}

func cjrDump(b: Array<Byte>, n: Int64): String {
    var s = "["
    var i: Int64 = 0
    while (i < n && i < Int64(b.size)) {
        s += "${b[i]}"
        if (i + 1 < n && i + 1 < Int64(b.size)) { s += "," }
        i += 1
    }
    s += "]"
    s
}

func cjrReadTrace(tag: String): String {
    let p = "${getTempDirectory().join("cjhunt_hlt_cb_${tag}.log")}"
    let f = File(p, OpenMode.Read)
    var acc = ArrayList<Byte>()
    while (true) {
        let buf = Array<Byte>(256, repeat: UInt8(0))
        let k = f.read(buf)
        if (k <= 0) { break }
        for (i in 0..k) { acc.add(buf[i]) }
    }
    f.close()
    String.fromUtf8(acc.toArray())
}

func cjrChildRaw(tag: String) {
    cjrTrace("raw_${tag}", "start")
    let cin = getStdIn()
    let buf = Array<Byte>(64, repeat: UInt8(0))
    let k = cin.read(buf)
    cjrTrace("raw_${tag}", "raw-read k=${k} bytes=${cjrDump(buf, k)}")
    cjrTrace("raw_${tag}", "done")
}

func cjrChildLines(tag: String) {
    cjrTrace("lines_${tag}", "start")
    let cin = getStdIn()
    var n = 1
    while (n <= 3) {
        try {
            let l = cin.readln()
            if (let Some(v) <- l) {
                let vb = v.toArray()
                cjrTrace("lines_${tag}", "readln${n} Some len=${vb.size} bytes=${cjrDump(vb, Int64(vb.size))}")
            } else {
                cjrTrace("lines_${tag}", "readln${n} None")
            }
        } catch (e: Exception) {
            cjrTrace("lines_${tag}", "readln${n} THROW ${e.toString()}")
        }
        n += 1
    }
    cjrTrace("lines_${tag}", "done")
}

func cjrChildPrime(tag: String) {
    cjrTrace("prime_${tag}", "start")
    let cin = getStdIn()
    let buf = Array<Byte>(1, repeat: UInt8(0))
    let k = cin.read(buf)
    cjrTrace("prime_${tag}", "prime-read(1) k=${k}")
    var n = 1
    while (n <= 2) {
        try {
            let l = cin.readln()
            if (let Some(v) <- l) {
                let vb = v.toArray()
                cjrTrace("prime_${tag}", "readln${n} Some len=${vb.size}")
            } else {
                cjrTrace("prime_${tag}", "readln${n} None")
            }
        } catch (e: Exception) {
            cjrTrace("prime_${tag}", "readln${n} THROW ${e.toString()}")
        }
        n += 1
    }
    cjrTrace("prime_${tag}", "done")
}

func cjrWaitSafe(sub: SubProcess, sec: Int64): String {
    try {
        return "EXITED(${sub.wait(timeout: Duration.second * sec)})"
    } catch (e: Exception) {
        return "TIMEOUT-THROWN"
    }
}

func cjrChildMode(): Bool {
    let a = getCommandLine()
    return a.size > 1 && a[1].startsWith("cjr27")
}

@Test
class TestIoR27ConsoleRedirectedStdin {
    static let tmp = getTempDirectory()
    let fBom = "${getTempDirectory().join("cjhunt_hlt_cb_bom.bin")}"
    let fCrlf = "${getTempDirectory().join("cjhunt_hlt_cb_crlf.bin")}"
    let fGbk = "${getTempDirectory().join("cjhunt_hlt_cb_gbk.bin")}"
    let fBig = "${getTempDirectory().join("cjhunt_hlt_cb_big.bin")}"

    @BeforeAll
    func setup(): Unit {
        var bom = ArrayList<Byte>()
        bom.add(UInt8(0xEF)); bom.add(UInt8(0xBB)); bom.add(UInt8(0xBF))
        for (x in "hello line\r\n".toArray()) { bom.add(x) }
        for (x in "line2-no-nl".toArray()) { bom.add(x) }
        let w1 = File(fBom, OpenMode.Write)
        w1.write(bom.toArray())
        w1.close()
        let w2 = File(fCrlf, OpenMode.Write)
        w2.write("abc\r\ndef".toArray())
        w2.close()
        let w3 = File(fGbk, OpenMode.Write)
        w3.write([UInt8(0xC4), UInt8(0xE3), UInt8(0xBA), UInt8(0xC3), UInt8(0x0D),
            UInt8(0x0A), UInt8(0xC4), UInt8(0xE3)])
        w3.close()
        var big = ArrayList<Byte>()
        var i = 0
        while (i < 256) {
            big.add(UInt8(65 + (i % 26)))
            i += 1
        }
        let w4 = File(fBig, OpenMode.Write)
        w4.write(big.toArray())
        w4.close()
    }

    @AfterAll
    func cleanup(): Unit {
        for (p in [fBom, fCrlf, fGbk, fBig]) {
            let _ = removeIfExists(p)
        }
        for (t in ["raw_c2", "lines_c2", "lines_c6", "lines_c7", "prime_c8", "lines_c3", "raw_c3r",
            "raw_c9a", "raw_c9b"]) {
            let _ = removeIfExists("${getTempDirectory().join("cjhunt_hlt_cb_${t}.log")}")
        }
    }

    func runChild(args: Array<String>, sec: Int64): String {
        let self = getCommandLine()[0]
        let sub = launch(self, args, stdIn: ProcessRedirect.Discard,
            stdOut: ProcessRedirect.Discard, stdErr: ProcessRedirect.Discard)
        let st = cjrWaitSafe(sub, sec)
        try { sub.terminate(force: true) } catch (e: Exception) { }
        return st
    }

    func runChildStdin(args: Array<String>, src: File, sec: Int64): String {
        let self = getCommandLine()[0]
        let sub = launch(self, args, stdIn: ProcessRedirect.FromFile(src),
            stdOut: ProcessRedirect.Discard, stdErr: ProcessRedirect.Discard)
        let st = cjrWaitSafe(sub, sec)
        try { sub.terminate(force: true) } catch (e: Exception) { }
        return st
    }

    @TestCase
    func dispatch(): Unit {
        let argv = getCommandLine()
        if (argv.size > 1) {
            if (argv[1] == "cjr27raw") {
                cjrChildRaw(argv[2])
                exit(0)
            }
            if (argv[1] == "cjr27lines") {
                cjrChildLines(argv[2])
                exit(0)
            }
            if (argv[1] == "cjr27prime") {
                cjrChildPrime(argv[2])
                exit(0)
            }
        }
    }

    @TestCase
    func rawStdinPreservesCarriageReturn(): Unit {
        if (cjrChildMode()) { return }
        let src = File(fBom, OpenMode.Read)
        let st = runChildStdin(["cjr27raw", "c2"], src, 10)
        src.close()
        @Expect(st.startsWith("EXITED"), true)
        let trace = cjrReadTrace("raw_c2")
        @Expect(trace.contains("raw-read k=26"), true)
        @Expect(trace.contains("101,13,10"), true)
    }

    @TestCase
    func readlnBomPreservedAndCrlfSeparated(): Unit {
        if (cjrChildMode()) { return }
        let src = File(fBom, OpenMode.Read)
        let st = runChildStdin(["cjr27lines", "c2"], src, 10)
        src.close()
        @Expect(st.startsWith("EXITED"), true)
        let trace = cjrReadTrace("lines_c2")
        @Expect(trace.contains("readln1 Some len=13 bytes=[239,187,191"), true)
        @Expect(trace.contains("readln2 Some len=11"), true)
        @Expect(trace.contains("readln3 None"), true)
    }

    @TestCase
    func readlnCrlfSourceSplitCorrect(): Unit {
        if (cjrChildMode()) { return }
        let src = File(fCrlf, OpenMode.Read)
        let st = runChildStdin(["cjr27lines", "c6"], src, 10)
        src.close()
        @Expect(st.startsWith("EXITED"), true)
        let trace = cjrReadTrace("lines_c6")
        @Expect(trace.contains("readln1 Some len=3 bytes=[97,98,99]"), true)
        @Expect(trace.contains("readln2 Some len=3"), true)
        @Expect(trace.contains("readln3 None"), true)
    }

    @TestCase
    func readlnNoFinalNewlineTrailingToken(): Unit {
        if (cjrChildMode()) { return }
        let src = File(fBig, OpenMode.Read)
        let st = runChildStdin(["cjr27lines", "c7"], src, 10)
        src.close()
        @Expect(st.startsWith("EXITED"), true)
        let trace = cjrReadTrace("lines_c7")
        @Expect(trace.contains("readln1 Some len=256"), true)
        @Expect(trace.contains("readln2 None"), true)
    }

    @TestCase
    func readlnWorksAfterPrimedSmallRead(): Unit {
        if (cjrChildMode()) { return }
        let src = File(fBig, OpenMode.Read)
        let st = runChildStdin(["cjr27prime", "c8"], src, 10)
        src.close()
        @Expect(st.startsWith("EXITED"), true)
        let trace = cjrReadTrace("prime_c8")
        @Expect(trace.contains("prime-read(1) k=1"), true)
        @Expect(trace.contains("readln1 Some len=255"), true)
        @Expect(trace.contains("readln2 None"), true)
    }

    @TestCase
    func gbkLineFaceFailsLoudlyRawFacePassesBytes(): Unit {
        if (cjrChildMode()) { return }
        let src = File(fGbk, OpenMode.Read)
        let st = runChildStdin(["cjr27lines", "c3"], src, 10)
        src.close()
        @Expect(st.startsWith("EXITED"), true)
        let trace = cjrReadTrace("lines_c3")
        @Expect(trace.contains("THROW"), true)
        @Expect(trace.contains("Invalid UTF-8"), true)
        let srcR = File(fGbk, OpenMode.Read)
        let stR = runChildStdin(["cjr27raw", "c3r"], srcR, 10)
        srcR.close()
        @Expect(stR.startsWith("EXITED"), true)
        let traceR = cjrReadTrace("raw_c3r")
        @Expect(traceR.contains("196,227,186,195"), true)
        @Expect(traceR.contains("196,227"), true)
    }

    @TestCase
    func fromFileSharesPositionAcrossChildren(): Unit {
        if (cjrChildMode()) { return }
        let src = File(fBig, OpenMode.Read)
        let stA = runChildStdin(["cjr27raw", "c9a"], src, 10)
        @Expect(stA.startsWith("EXITED"), true)
        @Expect(cjrReadTrace("raw_c9a").contains("raw-read k=64"), true)
        let stB = runChildStdin(["cjr27raw", "c9b"], src, 10)
        @Expect(stB.startsWith("EXITED"), true)
        @Expect(cjrReadTrace("raw_c9b").contains("raw-read k=0"), true)
        @Expect(src.position, 256)
        src.close()
    }
}
