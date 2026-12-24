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

import std.unittest.*
import std.unittest.testmacro.*
import std.sync.*

// The name the runtime holds for `id`, or "<absent>" when the thread is not dumped.
func snapshotName(id: Int64): String {
    for (s in ThreadSnapshot.dumpAllThreads()) {
        if (s.id == id) {
            return s.name
        }
    }
    return "<absent>"
}

@Test
class TestThreadNameRace {
    // Two setters rename the same live `Thread` concurrently. The stdlib view
    // (`Thread.name`) and the runtime view (`ThreadSnapshot.dumpAllThreads()`)
    // must agree once both setters of a round have returned: the last `_name`
    // store and the last `CJ_MRT_SetCJThreadName` call are one critical section.
    @TestCase
    func concurrentRenameKeepsBothViewsEqual(): Unit {
        // The FFI name write is skipped once the underlying CJ thread is gone,
        // so the target has to stay alive for the whole test.
        let target = spawn {
            while (!Thread.currentThread.hasPendingCancellation) {
                sleep(Duration.millisecond * 10)
            }
        }
        let live = target.thread
        let tid = live.id
        let rounds = 500
        var diverged = 0
        var firstStdlib = ""
        var firstRuntime = ""
        for (r in 0..rounds) {
            // A fresh barrier per round releases both setters together, so the
            // two renames overlap; a one-shot `Barrier` cannot be reused.
            let bar = Barrier(2)
            let setters = Array<Future<Unit>>(2, { idx =>
                let newName = "setter-${idx}-round-${r}"
                spawn {
                    bar.wait()
                    live.name = newName
                }
            })
            for (s in setters) {
                s.get()
            }
            // Both setters have returned: the views must agree.
            let stdlibName = live.name
            let runtimeName = snapshotName(tid)
            if (stdlibName != runtimeName) {
                if (diverged == 0) {
                    firstStdlib = stdlibName
                    firstRuntime = runtimeName
                }
                diverged++
            }
        }
        if (diverged > 0) {
            @Fail("thread name views diverged in ${diverged} of ${rounds} rounds, first: " +
                "Thread.name=\"${firstStdlib}\" snapshot=\"${firstRuntime}\"")
        }
        // Both setters of the last round ran, and both views still agree after join.
        let lastStdlib = live.name
        @Expect(lastStdlib == "setter-0-round-${rounds - 1}" ||
            lastStdlib == "setter-1-round-${rounds - 1}", true)
        @Expect(snapshotName(tid), lastStdlib)
        target.cancel()
        target.get()
    }
}
