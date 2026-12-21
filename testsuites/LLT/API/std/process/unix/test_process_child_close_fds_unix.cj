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
import std.process.*
import std.unittest.*
import std.unittest.testmacro.*

/*
 * Guard for issue 1310 (close_fds semantics): a child spawned by
 * std.process must not inherit descriptors the parent happens to hold
 * (opened files, a sibling process's stdin pipe, cached /dev/null).
 * Counting uses the differential method from the issue: compare a fresh
 * child's descriptor count with and without extra holders in the parent,
 * so the assertion does not depend on an absolute count.
 */
@Test
class ChildInheritedDescriptorTest {
    func childDescriptorCount(): Int64 {
        // /dev/fd works on both Linux (symlink to /proc/self/fd) and BSD/macOS.
        let (_, out, _) = executeWithOutput("sh", ["-c", "ls /dev/fd | wc -l"])
        var value: Int64 = 0
        var started = false
        for (b in out) {
            if (b >= 48 && b <= 57) {
                value = value * 10 + Int64(b) - 48
                started = true
            } else if (started) {
                break
            }
        }
        return value
    }

    @TestCase
    func testChildDoesNotInheritParentDescriptors(): Unit {
        let baseline = childDescriptorCount()
        @Expect(baseline > 0, true) // sanity: the counting child produced a number

        // Hold what a real service would hold: an open file (secret/log) and
        // a live sibling subprocess whose stdin pipe stays open in the parent.
        let guardPath = "/tmp/cj-1310-fd-guard-" + Process.current.pid.toString() + ".txt"
        let file = File(guardPath, OpenMode.Write)
        file.write("sensitive".toArray())
        file.flush()
        let sibling = launch("sleep", ["10"], stdIn: Pipe)

        let withHolders = childDescriptorCount()

        sibling.terminate(force: true)
        sibling.wait()
        file.close()
        try {
            removeIfExists(guardPath)
        } catch (_: FSException) {
        }

        println("child descriptors: baseline=${baseline}, with-holders=${withHolders}")
        @Expect(withHolders, baseline)
    }
}
