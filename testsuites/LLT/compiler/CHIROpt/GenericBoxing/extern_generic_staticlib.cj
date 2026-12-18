// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC: %compiler %cmp_opt %enableO2 %enableFuncInlining -Woff unused --output-type=staticlib %f -o %output

// Issue #1735: keep an open generic Extern<T> in a public static library function.
public class Trt <: ForeignRuntime<Trt> {
    public static func memberAccess(e: Extern<Trt>, field: String): Extern<Trt> { Extern<Trt>(0) }
    public static func indexedAccess(e: Extern<Trt>, i: Any): Extern<Trt> { Extern<Trt>(0) }
    public static func memberUpdate(e: Extern<Trt>, f: String, v: Any): Unit {}
    public static func indexedUpdate(e: Extern<Trt>, i: Any, v: Any): Unit {}
    public static func functionCall(e: Extern<Trt>, args: Array<Any>): Extern<Trt> { Extern<Trt>(0) }
    public static func fromExtern<R>(h: Extern<Trt>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<Trt> { Extern<Trt>(v) }
}

public func gHand<T>(e: Extern<T>): Extern<Trt> where T <: ForeignRuntime<T> {
    Trt.toExtern<Extern<T>>(e)
}
