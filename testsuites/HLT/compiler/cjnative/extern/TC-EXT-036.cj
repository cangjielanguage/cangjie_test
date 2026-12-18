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

// TC-EXT-036: a bare-None argument with an Extern element target crashes the
// variadic re-encode pass -- the second conversion pass dereferences a null
// Spec: TP 3.3 rejected list (the program is invalid and must be rejected
//   without crashing); ARCH 4.1.2; s_matrix S-071 adjacent; seat 3
//   (issues/extern/3) shares the ChkVariadicCallExpr surface.
// Intent: Asserts the correct behavior: the invalid call is rejected with an
//   ordinary type diagnostic (provisional wording, fix pending). Failure
//   signal: while the variadic re-encode null-dereference bug (issues/
//   extern/5) is present, the compile crashes (signal 11) and this case is
//   RED; it turns green once the fix lands.
// Steps:
//   1. Declare: a runtime, a variadic-sugar call target with an
//      Array<Extern<RT>> parameter.
//   2. Trigger: pass bare None as the argument.
//   3. Assert: compilation fails with exit code 1 and the type diagnostic
//      (no crash -- the crash itself is the pinned defect indicator).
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
