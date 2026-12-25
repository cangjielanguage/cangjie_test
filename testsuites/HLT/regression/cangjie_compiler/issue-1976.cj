/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan is deprecated

// TC-EXT-REG-1976: a call whose runtime functions carry @Deprecated must report the
// deprecation after the desugaring creates the runtime calls
// Spec: ARCH 3.2.2 (the desugared call is semantically the hand-written call the
//   compiler rejects); the deprecation walk must cover desugar-created calls.
// Intent: Pins the FIXED behavior: compilation fails with the deprecation
//   diagnostic. Currently EXCLUDED from runs (silent acceptance reproduces).
// Steps:
//   1. Declare: a runtime whose seven functions carry @Deprecated.
//   2. Trigger: the implicit toExtern conversion against that runtime.
//   3. Assert: compilation fails with the deprecation diagnostic.
// 
// Issue: https://gitcode.com/Cangjie/cangjie_compiler/issues/1976 (open)
// Reg: 回归席——本目录为 gitcode 上游 issue 回归套；关闭后从屏蔽列表摘除并保持常绿
// 

// TC-EXT-041: the implicit toExtern conversion on a runtime with @Deprecated static functions
// compiles silently -- the deprecation walk (PostTypeCheck) runs BEFORE
// the desugaring creates the runtime calls, and no pass re-runs it
// Spec: ARCH 3.2.2 (the desugared call is semantically the hand-written
//   call the compiler rejects); TP 3.2; s_matrix S-011 adjacent.
// Intent: Pins the OBSERVED acceptance: the program compiles without any
//   deprecation diagnostic although the runtime's static functions are
//   @Deprecated. Failure signal: when a pass re-runs the deprecation walk
//   after the desugaring, the compile fails with 'is deprecated' and this
//   case turns red -- then flip or retire it.
// Steps:
//   1. Declare: a runtime whose seven functions carry @Deprecated.
//   2. Trigger: the implicit toExtern conversion against that runtime.
//   3. Assert: compilation succeeds and no deprecation diagnostic appears
//      (the bypass is the pinned defect).
// 
class RT <: ForeignRuntime<RT> {
    public static func memberAccess(e: Extern<RT>, field: String): Extern<RT> {
        Extern<RT>((Extern.getPayload(e) as Int64).getOrThrow() + 1)
    }
    public static func indexedAccess(_: Extern<RT>, _: Any): Extern<RT> {
        throw ExternIndexedAccessException("not implemented")
    }
    public static func memberUpdate(_: Extern<RT>, _: String, _: Any): Unit { () }
    public static func indexedUpdate(_: Extern<RT>, _: Any, _: Any): Unit { () }
    public static func functionCall(e: Extern<RT>, args: Array<Any>): Extern<RT> {
        Extern<RT>((Extern.getPayload(e) as Int64).getOrThrow() + args.size)
    }
    public static func fromExtern<R>(h: Extern<RT>): R {
        match (None<R>) {
            case _: Option<Int64> => (Extern.getPayload(h) as R).getOrThrow()
            case _ => throw ExternConversionException("not implemented")
        }
    }
    @Deprecated[message: "handle creation is not supported", strict: true]
    public static func toExtern<R>(v: R): Extern<RT> { println("called anyway"); Extern<RT>(v) }
}

main(): Int64 {
    let e: Extern<RT> = 41
    println(RT.fromExtern<Int64>(e))
    0
}
