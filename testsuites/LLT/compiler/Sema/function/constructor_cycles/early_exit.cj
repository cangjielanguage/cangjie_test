// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %output | compare %f
// ASSERT: scan 42
// ASSERT: scan break,continue
// ASSERT: scan stop

class A {
    init(n: Int64) { step(n) }
}

func step(n: Int64): Unit {
    if (n == 0) { return }
    A(n - 1)
}

class Entry {
    let value = lookup(false)
    init() {}
}

func lookup(create: Bool): Int64 {
    if (!create) { return 42 }
    try { 42 } catch (_: Exception) { Entry().value }
}

class Safe {
    let value = read()
    init() {}
}

func read(): Int64 {
    try { 42 } catch (_: Exception) { Safe().value }
}

class BreakCase {
    init(n: Int64) { stepBreak(n) }
}

func stepBreak(n: Int64): Unit {
    do {
        if (n == 0) { break }
        BreakCase(n - 1)
    } while (false)
}

class ContinueCase {
    init(n: Int64) { stepContinue(n) }
}

func stepContinue(n: Int64): Unit {
    do {
        if (n == 0) { continue }
        ContinueCase(n - 1)
    } while (false)
}

class StopCase {
    init(n: Int64) { stepStop(n) }
}

func stop(): Nothing { throw Exception("stop") }

func stepStop(n: Int64): Unit {
    if (n == 0) { stop() }
    StopCase(n - 1)
}

main(): Unit {
    A(3)
    println(Entry().value + Safe().value - 42)
    BreakCase(3)
    ContinueCase(3)
    println("break,continue")
    try {
        StopCase(3)
        ()
    } catch (e: Exception) {
        println(e.message)
    }
}
