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

import std.process.*
import std.io.*
import std.fs.*
import std.env.*
import std.sync.*
import std.time.*
import std.collection.*


class BoxBytes {
    var v = ArrayList<Byte>()
    var done = AtomicInt64(0)
}

func drainBytes(s: InputStream, box: BoxBytes, sec: Int64): Unit {
    spawn {
        let dl = DateTime.now() + Duration.second * sec
        while (DateTime.now() < dl) {
            let buf = Array<Byte>(4096, repeat: UInt8(0))
            let k = s.read(buf)
            if (k == 0) { break }
            if (k > 0) {
                for (i in 0..k) { box.v.add(buf[i]) }
            }
        }
        box.done.fetchAdd(1)
    }
}

func waitBox(box: BoxBytes, sec: Int64): Bool {
    let dl = DateTime.now() + Duration.second * sec
    while (box.done.load() == 0 && DateTime.now() < dl) {
        sleep(Duration.millisecond * 50)
    }
    return box.done.load() != 0
}

func childOutLf() {
    getStdOut().write("a\nb\n".toArray())
    getStdOut().flush()
    sleep(Duration.second * 3)
}

func childOutCrLf() {
    getStdOut().write("a\r\nb\r\n".toArray())
    getStdOut().flush()
    sleep(Duration.second * 3)
}

func childErrLf() {
    getStdErr().write("x\ny\n".toArray())
    getStdErr().flush()
    sleep(Duration.second * 3)
}

func wfChildMode(): Bool {
    let a = getCommandLine()
    return a.size > 1 && a[1].startsWith("wf")
}

func childFileControl(p: String) {
    let f = File(p, OpenMode.Write)
    f.write("a\nb\n".toArray())
    f.close()
}

func bytesMatch(b: ArrayList<Byte>, expect: Array<Byte>): Bool {
    if (b.size != expect.size) { return false }
    var i = 0
    while (i < expect.size) {
        if (b[i] != expect[i]) { return false }
        i += 1
    }
    return true
}

func dumpB(b: ArrayList<Byte>): String {
    var s = ""
    for (x in b) { s += "${x}," }
    s
}

func bytesSubsequence(b: ArrayList<Byte>, expect: Array<Byte>): Bool {
    var i = 0
    var j = 0
    while (j < expect.size && i < b.size) {
        if (b[i] == expect[j]) { j += 1 }
        i += 1
    }
    return j == expect.size
}

func bytesMatchPrefix(b: ArrayList<Byte>, expect: Array<Byte>): Bool {
    if (b.size < expect.size) { return false }
    var i = 0
    while (i < expect.size) {
        if (b[i] != expect[i]) { return false }
        i += 1
    }
    return true
}

@Test
class TestIoR28WriteFidelity {
    let pf = "${getTempDirectory().join("cjhunt_hlt_wf_control.txt")}"

    @BeforeAll
    func setup(): Unit {
        let _ = removeIfExists(pf)
    }

    @AfterAll
    func cleanup(): Unit {
        let _ = removeIfExists(pf)
    }

    @TestCase
    func dispatch(): Unit {
        let a = getCommandLine()
        if (a.size > 1) {
            if (a[1] == "wfoutlf") { childOutLf(); exit(0) }
            if (a[1] == "wfoutcrlf") { childOutCrLf(); exit(0) }
            if (a[1] == "wferrlf") { childErrLf(); exit(0) }
        }
    }

    @TestCase
    func stdoutLfUnexpanded(): Unit {
        if (wfChildMode()) { return }
        let argv = getCommandLine()
        let self = argv[0]
        let sub = launch(self, ["wfoutlf"], stdIn: ProcessRedirect.Discard,
            stdOut: ProcessRedirect.Pipe, stdErr: ProcessRedirect.Discard)
        let box = BoxBytes()
        drainBytes(sub.stdOutPipe, box, 3)
        waitBox(box, 4)
        try { sub.terminate(force: true) } catch (e: Exception) { }
        let expect = [UInt8(97), UInt8(10), UInt8(98), UInt8(10)]
        @Expect(bytesSubsequence(box.v, expect), true)
    }

    @TestCase
    func stdoutCrlfVerbatim(): Unit {
        if (wfChildMode()) { return }
        let argv = getCommandLine()
        let self = argv[0]
        let sub = launch(self, ["wfoutcrlf"], stdIn: ProcessRedirect.Discard,
            stdOut: ProcessRedirect.Pipe, stdErr: ProcessRedirect.Discard)
        let box = BoxBytes()
        drainBytes(sub.stdOutPipe, box, 3)
        waitBox(box, 4)
        try { sub.terminate(force: true) } catch (e: Exception) { }
        let expect = [UInt8(97), UInt8(13), UInt8(10), UInt8(98), UInt8(13), UInt8(10)]
        @Expect(bytesSubsequence(box.v, expect), true)
    }

    @TestCase
    func stderrLfUnexpanded(): Unit {
        if (wfChildMode()) { return }
        let argv = getCommandLine()
        let self = argv[0]
        let sub = launch(self, ["wferrlf"], stdIn: ProcessRedirect.Discard,
            stdOut: ProcessRedirect.Discard, stdErr: ProcessRedirect.Pipe)
        let box = BoxBytes()
        drainBytes(sub.stdErrPipe, box, 3)
        waitBox(box, 4)
        try { sub.terminate(force: true) } catch (e: Exception) { }
        let expect = [UInt8(120), UInt8(10), UInt8(121), UInt8(10)]
        @Expect(bytesMatch(box.v, expect), true)
    }

    @TestCase
    func fileFaceControlClean(): Unit {
        if (wfChildMode()) { return }
        let f = File(pf, OpenMode.Write)
        f.write("a\nb\n".toArray())
        f.close()
        let r = File(pf, OpenMode.Read)
        var got = ArrayList<Byte>()
        while (true) {
            let buf = Array<Byte>(64, repeat: UInt8(0))
            let k = r.read(buf)
            if (k == 0) { break }
            for (i in 0..k) { got.add(buf[i]) }
        }
        r.close()
        let expect = [UInt8(97), UInt8(10), UInt8(98), UInt8(10)]
        @Expect(bytesMatch(got, expect), true)
    }
}
