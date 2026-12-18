// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: ../pick_defination.py
// EXEC: %compiler %cmp_opt %enableFuncInlining %dumpCHIRDebug -Woff unused --output-type=staticlib %f
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_FunctionInline.chirtxt" "Func @_CN7default15explicitConvertIG_" | compare %f
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_FunctionInline.chirtxt" "Func @_CN7default15implicitConvertIG_" | compare %f
// EXEC: %compiler %cmp_opt %enableFuncInlining -Woff unused %f -o %output
// RUN-EXEC: %run %output
// ASSERT: scan Box(
// ASSERT: scan-not CastToConcrete(

public class Runtime <: ForeignRuntime<Runtime> {
    public static func memberAccess(e: Extern<Runtime>, field: String): Extern<Runtime> { Extern<Runtime>(0) }
    public static func indexedAccess(e: Extern<Runtime>, i: Any): Extern<Runtime> { Extern<Runtime>(0) }
    public static func memberUpdate(e: Extern<Runtime>, f: String, v: Any): Unit {}
    public static func indexedUpdate(e: Extern<Runtime>, i: Any, v: Any): Unit {}
    public static func functionCall(e: Extern<Runtime>, args: Array<Any>): Extern<Runtime> { Extern<Runtime>(0) }
    public static func fromExtern<R>(h: Extern<Runtime>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<Runtime> { Extern<Runtime>(v) }
}

public func explicitConvert<T>(value: Extern<T>): Extern<Runtime> where T <: ForeignRuntime<T> {
    Runtime.toExtern<Extern<T>>(value)
}

public func implicitConvert<T>(value: Extern<T>): Extern<Runtime> where T <: ForeignRuntime<T> {
    value
}

main(): Int64 {
    let original = Extern<Runtime>(42)
    let explicitResult = explicitConvert(original)
    let explicitPayload = (Extern.getPayload(explicitResult) as Extern<Runtime>).getOrThrow()
    if ((Extern.getPayload(explicitPayload) as Int64).getOrThrow() != 42) {
        throw Exception("explicit conversion lost the nested Extern payload")
    }
    let implicitResult = implicitConvert(original)
    let implicitPayload = (Extern.getPayload(implicitResult) as Extern<Runtime>).getOrThrow()
    if ((Extern.getPayload(implicitPayload) as Int64).getOrThrow() != 42) {
        throw Exception("implicit conversion lost the nested Extern payload")
    }
    return 0
}
