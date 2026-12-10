/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// DEPENDENCE: ./testHelper/launch_fd_count.c
// (Unix) EXEC: gcc -c launch_fd_count.c -o launch_fd_count.o
// (Unix) EXEC: ar rcs liblaunch_fd_count.a launch_fd_count.o
// (Unix) EXEC: %compiler %cmp_opt %f -L. -llaunch_fd_count -o %output %cmp_utest_opt
// (Unix) EXEC: %run %run_opt %output %run_utest_opt

import std.io.*
import std.process.*
import std.unittest.*
import std.unittest.testmacro.*

foreign {
    func CountLaunchTestDescriptors(): Int64
}

@Test
class LaunchDescriptorCleanupTest {
    func descriptorCount(): Int64 {
        let count = unsafe { CountLaunchTestDescriptors() }
        @Expect(count >= 0, true)
        return count
    }

    func failedLaunch(mode: Int64): Unit {
        // An absolute nonexistent path cannot unexpectedly resolve through PATH.
        let command = "/dev/null/cangjie-issue1309-missing"
        @ExpectThrows[ProcessException](
            if (mode == 2) {
                launch(command, [], stdOut: Pipe, stdErr: Pipe)
            } else if (mode == 3) {
                launch(command, [], stdIn: Pipe, stdOut: Pipe, stdErr: Pipe)
            } else {
                launch(command, [])
            }
        )
    }

    func checkFailedLaunches(mode: Int64): Unit {
        failedLaunch(mode)
        let before = descriptorCount()
        for (_ in 0..20) {
            failedLaunch(mode)
        }
        let after = descriptorCount()
        println("redirects=${mode}: before=${before}, after=${after}")
        @Expect(after, before)
    }

    @TestCase
    func testFailedLaunchWithTwoPipes(): Unit {
        checkFailedLaunches(2)
    }

    @TestCase
    func testFailedLaunchWithThreePipes(): Unit {
        checkFailedLaunches(3)
    }

    @TestCase
    func testFailedLaunchWithoutPipes(): Unit {
        checkFailedLaunches(0)
    }

    func readAll(stream: InputStream): String {
        let buffer = Array<Byte>(1, repeat: 0)
        var result = ""
        while (stream.read(buffer) > 0) {
            result += String.fromUtf8(buffer)
        }
        return result
    }

    @TestCase
    func testSuccessfulPipesAndExitStatus(): Unit {
        let child = launch("/bin/sh",
            ["-c", "IFS= read -r value; printf 'out:%s' \"$value\"; printf 'err:%s' \"$value\" >&2; exit 7"],
            stdIn: Pipe, stdOut: Pipe, stdErr: Pipe)
        child.stdInPipe.write("hello\n".toArray())
        child.stdInPipe.flush()
        // wait closes the streams, so consume their remaining bytes first.
        let output = readAll(child.stdOutPipe)
        let error = readAll(child.stdErrPipe)
        @Expect(child.wait(), 7)
        @Expect(output, "out:hello")
        @Expect(error, "err:hello")
    }
}
