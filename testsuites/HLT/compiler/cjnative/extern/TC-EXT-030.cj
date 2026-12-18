/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f
// ASSERT: scan genclass:GenRT.memberAccess;
// ASSERT: scan genstruct:GenS.memberAccess;
// ASSERT: scan geniface:GenI.memberAccess;

// TC-EXT-030: the runtime type ITSELF may be generic -- a self-
// parameterized class/struct/interface GenX<T> <: ForeignRuntime<GenX<T>>
// satisfies the bound, and static calls from an instantiated runtime
// (GenRT<Int64>.toExtern<Int64>(1)) plus dynamic operations all dispatch
// Spec: ARCH 3.1 (Extern<T> where T <: ForeignRuntime<T> -- the bound is
//   satisfied by the self-parameterized conformance); TP 3.2's declaration
//   list is non-exhaustive on generics; s_matrix S-013 adjacent.
// Intent: three generic runtime kinds each dispatch their dynamic member
//   access after instantiation (statics MUST be qualified with the type
//   argument: GenRT<Int64>.toExtern<Int64>(1), not GenRT.toExtern).
//   Failure signal: a rejection or a missing dispatch.
var gTrace: String = ""

class GenRT<T> <: ForeignRuntime<GenRT<T>> {
    public static func memberAccess(e: Extern<GenRT<T>>, field: String): Extern<GenRT<T>> {
        gTrace += "GenRT.memberAccess;"
        Extern<GenRT<T>>(0)
    }
    public static func indexedAccess(e: Extern<GenRT<T>>, i: Any): Extern<GenRT<T>> { Extern<GenRT<T>>(0) }
    public static func memberUpdate(e: Extern<GenRT<T>>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<GenRT<T>>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<GenRT<T>>, args: Array<Any>): Extern<GenRT<T>> { Extern<GenRT<T>>(0) }
    public static func fromExtern<R>(h: Extern<GenRT<T>>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<GenRT<T>> { Extern<GenRT<T>>(v) }
}

struct GenS<T> <: ForeignRuntime<GenS<T>> {
    public static func memberAccess(e: Extern<GenS<T>>, field: String): Extern<GenS<T>> {
        gTrace += "GenS.memberAccess;"
        Extern<GenS<T>>(0)
    }
    public static func indexedAccess(e: Extern<GenS<T>>, i: Any): Extern<GenS<T>> { Extern<GenS<T>>(0) }
    public static func memberUpdate(e: Extern<GenS<T>>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<GenS<T>>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<GenS<T>>, args: Array<Any>): Extern<GenS<T>> { Extern<GenS<T>>(0) }
    public static func fromExtern<R>(h: Extern<GenS<T>>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<GenS<T>> { Extern<GenS<T>>(v) }
}

interface GenI<T> <: ForeignRuntime<GenI<T>> {
    static func memberAccess(e: Extern<GenI<T>>, field: String): Extern<GenI<T>> {
        gTrace += "GenI.memberAccess;"
        Extern<GenI<T>>(0)
    }
    static func indexedAccess(e: Extern<GenI<T>>, i: Any): Extern<GenI<T>> { Extern<GenI<T>>(0) }
    static func memberUpdate(e: Extern<GenI<T>>, f: String, v: Any): Unit { }
    static func indexedUpdate(e: Extern<GenI<T>>, i: Any, v: Any): Unit { }
    static func functionCall(e: Extern<GenI<T>>, args: Array<Any>): Extern<GenI<T>> { Extern<GenI<T>>(0) }
    static func fromExtern<R>(h: Extern<GenI<T>>): R { (Extern.getPayload(h) as R).getOrThrow() }
    static func toExtern<R>(v: R): Extern<GenI<T>> { Extern<GenI<T>>(v) }
}

main(): Int64 {
    let a: Extern<GenRT<Int64>> = GenRT<Int64>.toExtern<Int64>(1)
    gTrace = "genclass:"
    let _ = a.f
    println(gTrace)
    let b: Extern<GenS<Int64>> = GenS<Int64>.toExtern<Int64>(1)
    gTrace = "genstruct:"
    let _ = b.f
    println(gTrace)
    let c: Extern<GenI<Int64>> = GenI<Int64>.toExtern<Int64>(1)
    gTrace = "geniface:"
    let _ = c.g
    println(gTrace)
    0
}
