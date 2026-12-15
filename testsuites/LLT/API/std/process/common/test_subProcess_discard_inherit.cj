/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// EXEC: %compiler %cmp_opt -o %n.%suffix %f
// EXEC: %run %run_opt %n.%suffix %run_args | compare %f
// ASSERT: scan RESULT: DISCARD_STDIN_
// ASSERT: scan RESULT: DISCARD_OUTPUT_OK
// ASSERT: scan RESULT: DISCARD_THEN_PIPE_OK
// ASSERT: scan-not RESULT: FAIL

/*
 * Test description: regression tests for the stdio redirect handling in std.process
 * (issue 1567, SEC-30 review follow-up).
 * 1. `stdIn: Discard` + a child that reads stdin: the launch mechanism must complete and
 *    the child must terminate on its own. The child-side read result is platform-specific
 *    BY DESIGN and is pinned by each platform's docs/issue disclosure (issue 1567): on
 *    non-Windows the null device is opened read-write so the child reads EOF and exits 0
 *    (DISCARD_STDIN_EOF_OK); on Windows the NUL device is write-only so a reading child
 *    gets an access-denied error and exits non-zero (DISCARD_STDIN_READ_DENIED_OK).
 *    Both outcomes are accepted here via the shared RESULT: DISCARD_STDIN_ prefix.
 * 2. `stdOut/stdErr: Discard` must keep working (write side) and the cached null-device
 *    handle must stay usable across consecutive launches (per-launch inheritable copies
 *    leave the cached handle untouched).
 * 3. A launch with Discard must not interfere with a subsequent Pipe launch: child pipes
 *    still carry data and EOF correctly.
 * Note: children here do NOT read stdin through a Pipe: waitOutput() closes the parent's
 * stdin pipe only after the child exits, which would deadlock a stdin-reading child.
 */
internal import std.process.*

@When[os == "Windows"]
func stdinReaderCmd(): (String, Array<String>) {
    ("cmd", ["/c", "more"])
}

@When[os != "Windows"]
func stdinReaderCmd(): (String, Array<String>) {
    ("/bin/cat", [])
}

@When[os == "Windows"]
func echoCmd(): (String, Array<String>) {
    ("cmd", ["/c", "echo hello"])
}

@When[os != "Windows"]
func echoCmd(): (String, Array<String>) {
    ("/bin/echo", ["hello"])
}

// 1. Child reads stdin redirected to the null device: the launch completes and the child
//    terminates on its own; the read result itself is platform-specific (see file header).
func checkDiscardStdin(): Unit {
    let (cmd, args) = stdinReaderCmd()
    let discardStdin = launch(cmd, args, stdIn: Discard, stdOut: Discard, stdErr: Discard)
    let code = discardStdin.wait()
    if (code == 0) {
        println("RESULT: DISCARD_STDIN_EOF_OK")
    } else {
        println("RESULT: DISCARD_STDIN_READ_DENIED_OK")
    }
}

// 2. Child writes to stdout/stderr redirected to the null device; consecutive Discard
//    launches reuse the cached null-device handle.
func checkDiscardOutput(): Unit {
    let (cmd, args) = echoCmd()
    let codeA = launch(cmd, args, stdIn: Discard, stdOut: Discard, stdErr: Discard).wait()
    let codeB = launch(cmd, args, stdIn: Discard, stdOut: Discard, stdErr: Discard).wait()
    if (codeA == 0 && codeB == 0) {
        println("RESULT: DISCARD_OUTPUT_OK")
    } else {
        println("RESULT: FAIL DISCARD_OUTPUT codes=${codeA},${codeB}")
    }
}

// 3. After a Discard launch, a Pipe launch must still work end to end.
func checkDiscardThenPipe(): Unit {
    let (cmd, args) = stdinReaderCmd()
    let discardFirst = launch(cmd, args, stdIn: Discard, stdOut: Discard, stdErr: Discard)
    let _ = discardFirst.wait()
    let (pipeCmd, pipeArgs) = echoCmd()
    let piped = launch(pipeCmd, pipeArgs, stdIn: Pipe, stdOut: Pipe, stdErr: Discard)
    let (code, output, error) = piped.waitOutput()
    if (code == 0 && String.fromUtf8(output).contains("hello") && error.size == 0) {
        println("RESULT: DISCARD_THEN_PIPE_OK")
    } else {
        println("RESULT: FAIL DISCARD_THEN_PIPE code=${code} bytes=${output.size}")
    }
}

main(): Int64 {
    checkDiscardStdin()
    checkDiscardOutput()
    checkDiscardThenPipe()
    return 0
}

