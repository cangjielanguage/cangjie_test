/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt -O2 --output-type=staticlib -o %n.a %f

// TC-EXT-REG-1735: an -O2 staticlib build of a generic body with a cross-runtime
// conversion must compile clean -- currently the inlined conversion drops the
// payload Any-box and the LLVM verifier aborts (ICE, exit 2)
// Spec: ARCH 3.2.1 (return conversion context, cross-runtime conversion legal);
//   the staticlib pipeline is the documented library build; -O0/-O1 and exe
//   builds are clean (trigger matrix).
// Intent: Pins the FIXED behavior: the -O2 staticlib build compiles (exit 0).
//   Currently EXCLUDED from runs (ICE reproduces).
// Steps:
//   1. Declare: package mylib with runtimes and gHand<T> performing the
//      hand-written cross-runtime conversion.
//   2. Trigger: build as staticlib at -O2.
//   3. Assert: compilation succeeds (exit 0, no ICE).
// 
// Issue: https://gitcode.com/Cangjie/cangjie_compiler/issues/1735 (open)
// Reg: 回归席——本目录为 gitcode 上游 issue 回归套；关闭后从屏蔽列表摘除并保持常绿
// 
package mylib

public class Trt <: ForeignRuntime<Trt> {
    public static func memberAccess(e: Extern<Trt>, field: String): Extern<Trt> { Extern<Trt>(0) }
    public static func indexedAccess(e: Extern<Trt>, i: Any): Extern<Trt> { Extern<Trt>(0) }
    public static func memberUpdate(e: Extern<Trt>, field: String, v: Any): Unit {}
    public static func indexedUpdate(e: Extern<Trt>, i: Any, v: Any): Unit {}
    public static func functionCall(e: Extern<Trt>, args: Array<Any>): Extern<Trt> { Extern<Trt>(0) }
    public static func fromExtern<R>(h: Extern<Trt>): R {
        match (None<R>) {
            case _: Option<Int64> => (Extern.getPayload(h) as R).getOrThrow()
            case _ => throw ExternConversionException("nope")
        }
    }
    public static func toExtern<R>(v: R): Extern<Trt> { Extern<Trt>(v) }
}

public class Trt2 <: ForeignRuntime<Trt2> {
    public static func memberAccess(e: Extern<Trt2>, field: String): Extern<Trt2> { Extern<Trt2>(0) }
    public static func indexedAccess(e: Extern<Trt2>, i: Any): Extern<Trt2> { Extern<Trt2>(0) }
    public static func memberUpdate(e: Extern<Trt2>, field: String, v: Any): Unit {}
    public static func indexedUpdate(e: Extern<Trt2>, i: Any, v: Any): Unit {}
    public static func functionCall(e: Extern<Trt2>, args: Array<Any>): Extern<Trt2> { Extern<Trt2>(0) }
    public static func fromExtern<R>(h: Extern<Trt2>): R {
        match (None<R>) {
            case _: Option<Int64> => (Extern.getPayload(h) as R).getOrThrow()
            case _ => throw ExternConversionException("nope")
        }
    }
    public static func toExtern<R>(v: R): Extern<Trt2> { Extern<Trt2>(v) }
}

// A cross-runtime conversion with a symbolic payload type: inside this generic
// body, converting an Extern<T> handle for an Extern<Trt> target produces
// Trt.toExtern<Extern<T>>(e) whose payload is the generic struct Extern<T>.

// probe A: HAND-WRITTEN toExtern<Extern<T>> call (no desugar involvement)
public func gHand<T>(e: Extern<T>): Extern<Trt> where T <: ForeignRuntime<T> {
    Trt.toExtern<Extern<T>>(e)
}
