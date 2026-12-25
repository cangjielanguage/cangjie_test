/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// (Unix) EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// (Unix) EXEC: %run %run_opt %output %run_utest_opt

import std.fs.*
import std.time.*
import std.process.*
import std.unittest.*
import std.unittest.testmacro.*

/*
 * Guard for issue 1310 review finding (errpipe on low descriptors): with the
 * parent's stdio redirected via FromFile and the error pipe relocated by
 * MoveFdAboveStderr, the write end must carry FD_CLOEXEC — otherwise it
 * survives exec, the grandchild (sleep) inherits it, and the parent blocks
 * in ReadError until the child exits (measured hang: 0.65s).
 *
 * The guard asserts launch returns immediately (elapsed well below the
 * child's 650ms sleep) and the child completes cleanly. Timing margins:
 * 300ms assertion vs 650ms sleep leaves more than 2x headroom; a real
 * regression pushes elapsed to ~650ms, far past the threshold.
 */
@Test
class ErrpipeLowFdTest {
    @TestCase
    func testSpawnReturnsImmediatelyWithFromFileRedirects(): Unit {
        // Unique per-process names: parallel runs and reruns cannot collide.
        let tag = Process.current.pid.toString()
        let inPath = "./e3_llt_in_" + tag + ".txt"
        let outPath = "./e3_llt_out_" + tag + ".txt"
        let errPath = "./e3_llt_err_" + tag + ".txt"

        try {
            let inWriter = File(inPath, OpenMode.Write)
            inWriter.write("x".toArray())
            inWriter.close()

            let outFile = File(outPath, OpenMode.Write)
            let errFile = File(errPath, OpenMode.Write)
            let inFile = File(inPath, OpenMode.Read)

            let start = MonoTime.now()
            let child = launch("/bin/sh", ["-c", "sleep 0.65; exit 0"],
                stdIn: FromFile(inFile), stdOut: FromFile(outFile), stdErr: FromFile(errFile))
            let launchElapsed = MonoTime.now() - start

            /* launch must return immediately (well before the child's 650ms
             * sleep ends): the relocated errpipe write end carries FD_CLOEXEC,
             * so the parent's ReadError gets EOF right away. A hang here would
             * push launchElapsed to ~650ms. */
            @Expect(launchElapsed < Duration.second * 300 / 1000, true) // << 650ms

            let code = child.wait()
            @Expect(code, 0)
            @Expect(child.isAlive(), false)
        } finally {
            for (p in [inPath, outPath, errPath]) {
                try {
                    removeIfExists(p)
                } catch (_: FSException) {
                }
            }
        }
    }
}
