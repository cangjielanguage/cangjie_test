/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt --output-type=staticlib -o %n-lib0.a %f
// EXEC: %compiler %cmp_opt -O2 --output-type=staticlib -o %n-lib2.a %f

// TC-EXT-035: an -O2 staticlib build of a generic body with a cross-runtime
// conversion aborts in the LLVM verifier -- the inlined generic runtime
// conversion drops the Any-box of the payload
// Spec: ARCH 3.2.1 (return conversion context; cross-runtime conversion) +
//   ARCH 4.3.2; the staticlib pipeline is the documented library build; the
//   same program is clean at -O0/-O1 and in executable builds.
// Intent: Asserts the correct behavior: BOTH staticlib stages compile clean
//   (exit 0) -- the -O2 lowering must keep the payload Any-box through the
//   inlined generic conversion. Failure signal: while the box-drop bug
//   (issues/extern/4) is present, the -O2 stage aborts with the ICE (exit
//   code 2) and this case is RED; it turns green once the fix lands.
// Steps:
//   1. Declare: package mylib with two runtimes and a generic function
//      gRet<T> whose body converts Extern<T> across runtimes to Extern<Trt>.
//   2. Trigger: build the package as a staticlib at -O0 (must be clean),
//      then at -O2.
//   3. Assert: both stages exit with code 0 -- the -O2 stage must compile
//      the archive exactly as cleanly as the -O0 stage.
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
public func gRet<T>(e: Extern<T>): Extern<Trt> where T <: ForeignRuntime<T> {
    e
}
