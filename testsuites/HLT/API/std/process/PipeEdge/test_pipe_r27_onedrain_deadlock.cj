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
import std.sync.*
import std.time.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

class PipeBox {
    var v: Int64 = -1
    var ms: Int64 = -1
    var err = ""
    var done = AtomicInt64(0)
}

func pdDrainTotalStatic(s: InputStream, sec: Int64): Int64 {
    var total: Int64 = 0
    let dl = DateTime.now() + Duration.second * sec
    while (DateTime.now() < dl) {
        let buf = Array<Byte>(8192, repeat: UInt8(0))
        let k = s.read(buf)
        if (k == 0) { break }
        if (k > 0) { total += k }
    }
    return total
}

func pdWaitSafe(sub: SubProcess, sec: Int64): String {
    try {
        return "EXITED(${sub.wait(timeout: Duration.second * sec)})"
    } catch (e: Exception) {
        return "TIMEOUT-THROWN"
    }
}

func pdTermSafe(sub: SubProcess) {
    try { sub.terminate(force: true) } catch (e: Exception) { }
}

func pdDrainWorker(s: InputStream, box: PipeBox, sec: Int64): Unit {
    spawn {
        try {
            var total: Int64 = 0
            let dl = DateTime.now() + Duration.second * sec
            while (DateTime.now() < dl) {
                let buf = Array<Byte>(8192, repeat: UInt8(0))
                let k = s.read(buf)
                if (k == 0) { break }
                if (k > 0) { total += k }
            }
            box.v = total
        } catch (e: Exception) {
            box.err = e.toString()
        }
        box.done.fetchAdd(1)
    }
}

func pdReadOnce(s: InputStream, box: PipeBox, sec: Int64): Unit {
    spawn {
        try {
            let t0 = DateTime.now()
            box.v = s.read(Array<Byte>(4096, repeat: UInt8(0)))
            let el = (DateTime.now() - t0).toMilliseconds()
            box.err = "ms=${el}"
        } catch (e: Exception) {
            box.v = -2
            box.err = e.toString()
        }
        box.done.fetchAdd(1)
    }
}

func pdWaitBox(box: PipeBox, sec: Int64): Bool {
    let dl = DateTime.now() + Duration.second * sec
    while (box.done.load() == 0 && DateTime.now() < dl) {
        sleep(Duration.millisecond * 50)
    }
    return box.done.load() != 0
}

func pdChildFloodErr() {
    let err = getStdErr()
    var i = 0
    while (i < 8) {
        err.write(Array<Byte>(32768, repeat: UInt8(69)))
        err.flush()
        i += 1
    }
}

func pdChildFloodOut() {
    let out = getStdOut()
    var i = 0
    while (i < 8) {
        out.write(Array<Byte>(32768, repeat: UInt8(70)))
        out.flush()
        i += 1
    }
}

func pdChildFloodErr128k() {
    let err = getStdErr()
    var i = 0
    while (i < 32) {
        err.write(Array<Byte>(4096, repeat: UInt8(79)))
        err.flush()
        i += 1
    }
}

func pdChildFloodErr8k() {
    let err = getStdErr()
    var i = 0
    while (i < 8) {
        err.write(Array<Byte>(1024, repeat: UInt8(83)))
        err.flush()
        i += 1
    }
}

func pdChildOut(n: Int64) {
    getStdOut().write(Array<Byte>(n, repeat: UInt8(83)))
    getStdOut().flush()
}

func pdChildSleepExit() {
    sleep(Duration.second * 2)
}

func pdWriteOnce(s: OutputStream, result: PipeBox): Unit {
    spawn {
        try {
            let t0 = DateTime.now()
            s.write(Array<Byte>(1024, repeat: UInt8(87)))
            s.flush()
            result.v = 1
            result.ms = (DateTime.now() - t0).toMilliseconds()
        } catch (e: Exception) {
            result.v = -2
        }
        result.done.fetchAdd(1)
    }
}

func pdChildMode(): Bool {
    let a = getCommandLine()
    return a.size > 1 && a[1].startsWith("pdr27")
}

@Test
class TestPipeR27OneDrainDeadlock {
    @TestCase
    func dispatch(): Unit {
        let argv = getCommandLine()
        if (argv.size > 1) {
            if (argv[1] == "pdr27flooderr") {
                pdChildFloodErr()
                exit(0)
            }
            if (argv[1] == "pdr27floodout") {
                pdChildFloodOut()
                exit(0)
            }
            if (argv[1] == "pdr27bigerr") {
                pdChildFloodErr128k()
                exit(0)
            }
            if (argv[1] == "pdr27sleep") {
                pdChildSleepExit()
                exit(0)
            }
            if (argv[1] == "pdr27err8k") {
                pdChildFloodErr8k()
                exit(0)
            }
            if (argv[1] == "pdr27out1k") {
                pdChildOut(1024)
                exit(0)
            }
        }
    }

    @TestCase
    func d1StderrFloodWaitsDeadlockThenRecoversFully(): Unit {
        if (pdChildMode()) { return }
        let self = getCommandLine()[0]
        let sub = launch(self, ["pdr27flooderr"], stdIn: ProcessRedirect.Discard,
            stdOut: ProcessRedirect.Discard, stdErr: ProcessRedirect.Pipe)
        let st = pdWaitSafe(sub, 5)
        @Expect(st.startsWith("TIMEOUT"), true)
        let box = PipeBox()
        pdDrainWorker(sub.stdErrPipe, box, 10)
        @Expect(pdWaitBox(box, 12), true)
        @Expect(box.v, 262144)
        let st2 = pdWaitSafe(sub, 5)
        @Expect(st2.startsWith("EXITED"), true)
        pdTermSafe(sub)
    }


    @TestCase
    func d3Err128kWaitFirstDeadlocksThenRecoversFully(): Unit {
        if (pdChildMode()) { return }
        let self = getCommandLine()[0]
        let sub = launch(self, ["pdr27bigerr"], stdIn: ProcessRedirect.Discard,
            stdOut: ProcessRedirect.Discard, stdErr: ProcessRedirect.Pipe)
        let st = pdWaitSafe(sub, 5)
        @Expect(st.startsWith("TIMEOUT"), true)
        let box = PipeBox()
        pdDrainWorker(sub.stdErrPipe, box, 10)
        @Expect(pdWaitBox(box, 12), true)
        @Expect(box.v, 131072)
        let st2 = pdWaitSafe(sub, 5)
        @Expect(st2.startsWith("EXITED"), true)
        pdTermSafe(sub)
    }

    @TestCase
    func d4WaitExitedThenPipeDataSurvives(): Unit {
        if (pdChildMode()) { return }
        let self = getCommandLine()[0]
        let sub = launch(self, ["pdr27out1k"], stdIn: ProcessRedirect.Discard,
            stdOut: ProcessRedirect.Pipe, stdErr: ProcessRedirect.Discard)
        let st = pdWaitSafe(sub, 8)
        @Expect(st.startsWith("EXITED"), true)
        let b1 = PipeBox()
        pdReadOnce(sub.stdOutPipe, b1, 5)
        @Expect(pdWaitBox(b1, 7), true)
        @Expect(b1.v >= 1024, true)
        let b2 = PipeBox()
        pdReadOnce(sub.stdOutPipe, b2, 5)
        @Expect(pdWaitBox(b2, 7), true)
        @Expect(b2.v, 0)
        let b3 = PipeBox()
        pdDrainWorker(sub.stdOutPipe, b3, 5)
        @Expect(pdWaitBox(b3, 7), true)
        @Expect(b3.v >= 1024, true)
        pdTermSafe(sub)
    }

    @TestCase
    func d5WaitBlockedDataIntactAfterDrain(): Unit {
        if (pdChildMode()) { return }
        let self = getCommandLine()[0]
        let sub = launch(self, ["pdr27err8k"], stdIn: ProcessRedirect.Discard,
            stdOut: ProcessRedirect.Discard, stdErr: ProcessRedirect.Pipe)
        let st = pdWaitSafe(sub, 5)
        @Expect(st.startsWith("EXITED") || st.startsWith("TIMEOUT"), true)
        let box = PipeBox()
        pdDrainWorker(sub.stdErrPipe, box, 10)
        @Expect(pdWaitBox(box, 12), true)
        @Expect(box.v, 8192)
        pdTermSafe(sub)
    }

    @TestCase
    func d2OneSideFloodOtherSideDrainHangs(): Unit {
        if (pdChildMode()) { return }
        let self = getCommandLine()[0]
        let sub = launch(self, ["pdr27floodout"], stdIn: ProcessRedirect.Discard,
            stdOut: ProcessRedirect.Pipe, stdErr: ProcessRedirect.Pipe)
        let box = PipeBox()
        pdDrainWorker(sub.stdErrPipe, box, 6)
        let returned = pdWaitBox(box, 8)
        @Expect(returned, false)
        @Expect(box.v, -1)
        let obox = PipeBox()
        pdDrainWorker(sub.stdOutPipe, obox, 10)
        @Expect(pdWaitBox(obox, 12), true)
        @Expect(obox.v >= 262144, true)
        let st2 = pdWaitSafe(sub, 5)
        @Expect(st2.startsWith("EXITED"), true)
        pdTermSafe(sub)
    }

    @TestCase
    func w3PostTerminatePipeStaysReadable(): Unit {
        if (pdChildMode()) { return }
        let self = getCommandLine()[0]
        let sub = launch(self, ["pdr27err8k"], stdIn: ProcessRedirect.Discard,
            stdOut: ProcessRedirect.Discard, stdErr: ProcessRedirect.Pipe)
        let st = pdWaitSafe(sub, 5)
        @Expect(st.startsWith("TIMEOUT"), true)
        pdTermSafe(sub)
        let g1 = PipeBox()
        pdReadOnce(sub.stdErrPipe, g1, 8)
        @Expect(pdWaitBox(g1, 10), true)
        @Expect(g1.v > 0, true)
        let t = pdDrainTotalStatic(sub.stdErrPipe, 5)
        @Expect(t, 0)
        pdTermSafe(sub)
    }

    @TestCase
    func w4WaitExitedStdinWriteThrows(): Unit {
        if (pdChildMode()) { return }
        let self = getCommandLine()[0]
        let sub = launch(self, ["pdr27sleep"], stdIn: ProcessRedirect.Pipe,
            stdOut: ProcessRedirect.Discard, stdErr: ProcessRedirect.Discard)
        let st = pdWaitSafe(sub, 15)
        @Expect(st.startsWith("EXITED"), true)
        let r = PipeBox()
        pdWriteOnce(sub.stdInPipe, r)
        @Expect(pdWaitBox(r, 8), true)
        @Expect(r.v, -2)
        pdTermSafe(sub)
    }
}
