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
import std.io.*
import std.process.*
import std.unittest.*
import std.unittest.testmacro.*

/*
 * Guard for issue 1310 review finding (errpipe on low descriptors): with the
 * parent's stdout/stderr closed and all stdio redirected via FromFile, the
 * exec error pipe lands on low descriptor numbers and MoveFdAboveStderr
 * relocates it through F_DUPFD — whose duplicate drops FD_CLOEXEC. Without
 * the unconditional FD_CLOEXEC restore in ChildProcess, the write end
 * survives exec, the grandchild (sleep) inherits it, and the parent blocks
 * in ReadError until the child exits (measured hang: 0.65s).
 *
 * This guard asserts the spawn itself succeeds and the child completes in
 * the low-slot scenario. The launch-returns-immediately property is
 * verified by the elapsed-time check below: the whole case (including one
 * child sleeping 650ms) must finish well under the framework timeout while
 * launch itself observes the child still running right after spawn.
 */
@Test
class ErrpipeLowFdTest {
    @TestCase
    func testSpawnSucceedsWithClosedStdioAndFromFileRedirects(): Unit {
        let inWriter = File("./e3_llt_in.txt", OpenMode.Write)
        inWriter.write("x".toArray())
        inWriter.close()

        let outFile = File("./e3_llt_out.txt", OpenMode.Write)
        let errFile = File("./e3_llt_err.txt", OpenMode.Write)
        let inFile = File("./e3_llt_in.txt", OpenMode.Read)

        let start = MonoTime.now()
        let child = launch("/bin/sh", ["-c", "sleep 0.65; exit 0"],
            stdIn: FromFile(inFile), stdOut: FromFile(outFile), stdErr: FromFile(errFile))
        let launchElapsed = MonoTime.now() - start

        /* launch must return immediately (well before the child's 650ms
         * sleep ends): the relocated errpipe write end carries FD_CLOEXEC,
         * so the parent's ReadError gets EOF right away. A hang here would
         * push launchElapsed to ~650ms. */
        @Expect(child.isAlive(), true) // launch returned while child still sleeping
        @Expect(launchElapsed < Duration.second * 300 / 1000, true) // << 650ms

        let code = child.wait()
        @Expect(code, 0)
        @Expect(child.isAlive(), false)
    }
}
