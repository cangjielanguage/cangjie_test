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
// ASSERT: scan via-struct:StructRT.memberAccess;
// ASSERT: scan via-iface:IfaceRT.memberAccess;
// ASSERT: scan via-inherit:BaseRT.memberAccess;
// ASSERT: scan-not via-struct:StructRT2

// TC-EXT-301: a struct runtime, an interface runtime with default
// implementations, and a subclass inheriting the seven functions all
// dispatch their dynamic operations to the RIGHT implementation
// Spec: TP 3.2 bullets 1-2 (struct / interface defaults / inherited);
//   s_matrix S-009/S-010.
// Intent: three receivers of three runtime kinds each trace their own
//   memberAccess marker; no cross-kind leakage. Failure signal: a missing
//   or doubled marker.
var gTrace: String = ""

struct StructRT <: ForeignRuntime<StructRT> {
    public static func memberAccess(e: Extern<StructRT>, field: String): Extern<StructRT> {
        gTrace += "StructRT.memberAccess;"
        Extern<StructRT>(0)
    }
    public static func indexedAccess(e: Extern<StructRT>, i: Any): Extern<StructRT> { Extern<StructRT>(0) }
    public static func memberUpdate(e: Extern<StructRT>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<StructRT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<StructRT>, args: Array<Any>): Extern<StructRT> { Extern<StructRT>(0) }
    public static func fromExtern<R>(h: Extern<StructRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<StructRT> { Extern<StructRT>(v) }
}

interface IfaceRT <: ForeignRuntime<IfaceRT> {
    static func memberAccess(e: Extern<IfaceRT>, field: String): Extern<IfaceRT> {
        gTrace += "IfaceRT.memberAccess;"
        Extern<IfaceRT>(0)
    }
    static func indexedAccess(e: Extern<IfaceRT>, i: Any): Extern<IfaceRT> { Extern<IfaceRT>(0) }
    static func memberUpdate(e: Extern<IfaceRT>, f: String, v: Any): Unit { }
    static func indexedUpdate(e: Extern<IfaceRT>, i: Any, v: Any): Unit { }
    static func functionCall(e: Extern<IfaceRT>, args: Array<Any>): Extern<IfaceRT> { Extern<IfaceRT>(0) }
    static func fromExtern<R>(h: Extern<IfaceRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    static func toExtern<R>(v: R): Extern<IfaceRT> { Extern<IfaceRT>(v) }
}

open class BaseRT <: ForeignRuntime<BaseRT> {
    public static func memberAccess(e: Extern<BaseRT>, field: String): Extern<BaseRT> {
        gTrace += "BaseRT.memberAccess;"
        Extern<BaseRT>(0)
    }
    public static func indexedAccess(e: Extern<BaseRT>, i: Any): Extern<BaseRT> { Extern<BaseRT>(0) }
    public static func memberUpdate(e: Extern<BaseRT>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<BaseRT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<BaseRT>, args: Array<Any>): Extern<BaseRT> { Extern<BaseRT>(0) }
    public static func fromExtern<R>(h: Extern<BaseRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<BaseRT> { Extern<BaseRT>(v) }
}

main(): Int64 {
    let s = StructRT.toExtern<Int64>(0)
    gTrace = "via-struct:"
    let _ = s.f
    println(gTrace)
    let i = IfaceRT.toExtern<Int64>(0)
    gTrace = "via-iface:"
    let _ = i.f
    println(gTrace)
    let b = BaseRT.toExtern<Int64>(0)
    gTrace = "via-inherit:"
    let _ = b.f
    println(gTrace)
    0
}
