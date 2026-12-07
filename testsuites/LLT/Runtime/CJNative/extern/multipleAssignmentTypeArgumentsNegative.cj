// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// RUN-EXEC-PIPE-1: %compiler %cmp_opt --error-count-limit all %f -o %output 2>&1 | compare %f
// ASSERT: scan-5 type arguments are not allowed on a dynamic member access of 'Extern'
// ASSERT: scan-not Internal Compiler Error
// ASSERT: scan-not Assertion

// A multiple assignment is desugared into one assignment per element, on a copy of each left value. A dynamic member
// access with type arguments among them is reported at its type arguments, also when nested or in a generic function.

class RT <: ForeignRuntime<RT> {
    public static func memberAccess(e: Extern<RT>, field: String): Extern<RT> { e }
    public static func indexedAccess(e: Extern<RT>, i: Any): Extern<RT> { e }
    public static func memberUpdate(e: Extern<RT>, field: String, v: Any): Unit {}
    public static func indexedUpdate(e: Extern<RT>, i: Any, v: Any): Unit {}
    public static func functionCall(e: Extern<RT>, args: Array<Any>): Extern<RT> { e }
    public static func fromExtern<R>(h: Extern<RT>): R { throw ExternConversionException("no") }
    public static func toExtern<R>(v: R): Extern<RT> { Extern<RT>(v) }
}

func generic<T>(e: Extern<T>): Unit where T <: ForeignRuntime<T> {
    var y: Int64 = 0
    (e.f<Int64>, y) = (1, 2)
}

main(): Int64 {
    let e = Extern<RT>(1)
    var y: Int64 = 0
    (e.f<Int64>, y) = (1, 2)
    ((y, e.f<Int64>), e.g<String, Int64>) = ((1, 2), 3)
    (e.f.g<Int64>, y) = (1, 2)
    generic(e)
    0
}
