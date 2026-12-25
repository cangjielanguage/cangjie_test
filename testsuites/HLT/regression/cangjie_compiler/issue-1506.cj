/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan generic type should be used with type argument
  // provisional wording (fix pending) -- anchor may need recalibration at fix time

// TC-EXT-REG-1506: passing None to a variadic Extern<RT> parameter must be rejected with an
// ordinary diagnostic -- currently the variadic re-encode crashes (signal 11)
// Spec: TP 3.3 rejected list; the invalid program must fail without crashing.
// Intent: Pins the FIXED behavior: compilation fails with a type diagnostic (not a
//   crash). Currently EXCLUDED from runs (SEGV reproduces on the pinned nightly).
// Steps:
//   1. Declare: a variadic-sugar call target with an Extern element parameter.
//   2. Trigger: pass bare None.
//   3. Assert: compilation fails with the type diagnostic (rc=1, no signal).
// 
// Issue: https://gitcode.com/Cangjie/cangjie_compiler/issues/1506 (open)
// Reg: 回归席——本目录为 gitcode 上游 issue 回归套；关闭后从屏蔽列表摘除并保持常绿
// 

// TC-EXT-036: a bare-None argument with an Extern element target crashes the
// variadic re-encode pass -- the second conversion pass dereferences a null
// Spec: TP 3.3 rejected list (the program is invalid and must be rejected
//   without crashing); ARCH 4.1.2; s_matrix S-071 adjacent; seat 3
//   (issues/extern/3) shares the ChkVariadicCallExpr surface.
// Intent: Pins the observed crash: the call fails type checking, the
//   variadic retry re-encodes it, and the re-check dereferences null --
//   signal 11, exit code 139. Failure signal: when the re-encode is
//   guarded, the compile fails with an ordinary diagnostic and this case
//   turns red -- then flip or retire it.
// Steps:
//   1. Declare: a runtime, a variadic-sugar call target with an
//      Array<Extern<RT>> parameter.
//   2. Trigger: pass bare None as the argument.
//   3. Assert: compilation crashes with signal 11 (EXEC-PIPE-139 pins the
//      left pipe rc) and the output contains Segmentation fault.
// 
public class RT <: ForeignRuntime<RT> {
    public static func memberAccess(e: Extern<RT>, field: String): Extern<RT> { Extern<RT>(0) }
    public static func indexedAccess(_: Extern<RT>, _: Any): Extern<RT> { Extern<RT>(0) }
    public static func memberUpdate(_: Extern<RT>, _: String, _: Any): Unit {}
    public static func indexedUpdate(_: Extern<RT>, _: Any, _: Any): Unit {}
    public static func functionCall(e: Extern<RT>, args: Array<Any>): Extern<RT> { Extern<RT>(0) }
    public static func fromExtern<R>(h: Extern<RT>): R { throw ExternConversionException("ni") }
    public static func toExtern<R>(v: R): Extern<RT> { Extern<RT>(v) }
}

func f(arr: Array<Extern<RT>>) { println(arr.size) }

main(): Int64 { f(None); 0 }
