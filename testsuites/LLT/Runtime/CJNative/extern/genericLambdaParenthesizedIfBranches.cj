// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -Woff unused -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f

class MockRT <: ForeignRuntime<MockRT> {
    public static func memberAccess(e: Extern<MockRT>, field: String): Extern<MockRT> { e }
    public static func indexedAccess(e: Extern<MockRT>, i: Any): Extern<MockRT> { e }
    public static func memberUpdate(e: Extern<MockRT>, field: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<MockRT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<MockRT>, args: Array<Any>): Extern<MockRT> { e }
    public static func fromExtern<R>(h: Extern<MockRT>): R { throw ExternConversionException("no") }
    public static func toExtern<R>(v: R): Extern<MockRT> { Extern<MockRT>(v) }
}

func eval<T>(f: Extern<MockRT>, b: T): Int64 {
    (Extern.getPayload(f) as () -> Int64).getOrThrow()()
}

func check(b: Bool): Unit {
    let y: Int64 = 7
    println(eval(({ => if (b) { y } else { 1 } }), b))
}

main() {
    check(true)
    check(false)
}

/* SCAN
7
1
*/
