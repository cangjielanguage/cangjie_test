// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// Issue #2149: a generic field's boxed mut receiver must be written back on throw.
// DEPENDENCE: check_exception_writeback.py
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// EXEC: %run %output | compare %f
// (DEBUG_OPTION) EXEC: %compiler %cmp_opt -O0 --dump-chir --dump-ir %f -o %output
// (DEBUG_OPTION) EXEC: %python check_exception_writeback.py %n
// EXEC: %compiler %cmp_opt -O1 %f -o %output
// EXEC: %run %output | compare %f
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// EXEC: %run %output | compare %f
// EXEC: %compiler %cmp_opt -O0 -g %f -o %output
// EXEC: %run %output | compare %f
// EXEC: %compiler %cmp_opt -O2 -g %f -o %output
// EXEC: %run %output | compare %f
// EXEC: %compiler %cmp_opt -O2 --fno-chir-function-inlining --fno-chir-devirtualization %f -o %output
// EXEC: %run %output | compare %f
// ASSERT: scan-full c2\n2\n

interface I {
    mut func inc(): Unit
}

public struct S <: I {
    public var v: Int64 = 0
    public mut func inc(): Unit {
        v += 1
        if (v > 1) { throw Exception("mid") }
    }
}

class Holder<T> where T <: I {
    var s: T
    init(s: T) { this.s = s }
    func bump(): Unit { s.inc() }
}

main(): Int64 {
    let h = Holder(S())
    try { h.bump() } catch (_: Exception) { println("c1") }
    try { h.bump() } catch (_: Exception) { println("c2") }
    println(h.s.v)
    return 0
}
