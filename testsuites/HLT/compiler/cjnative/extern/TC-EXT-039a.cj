/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan-1 trailing lambda cannot be used for non function nor option of function type

// TC-EXT-039a: the variadic re-encode drops the IMPLICIT_ADD argument when
// packing a trailing lambda into the compiler-built array literal, so the
// trailing-lambda ban never fires and the lambda matches the element type
// directly (Array<Extern<RT>> element target)
// Spec: lang-spec-5-function (trailing-lambda binding: the last parameter
//   must be a function type); TP 3.6 pack row; s_matrix S-029 adjacent;
//   seat 3 shares the ChkVariadicCallExpr surface.
// Intent: Asserts the correct behavior: the trailing-lambda ban fires for the
//   re-encoded call (Array<Extern<RT>> element target). Failure signal: while the IMPLICIT_ADD-drop
//   bug (issues/extern/8) is present, the lambda is silently absorbed and
//   this case is RED; it turns green once the fix lands.
// Steps:
//   1. Declare: a call target whose LAST parameter is an array type (not a
//      function type).
//   2. Trigger: the call with a trailing lambda against that array
//      parameter.
//   3. Assert: compilation succeeds and the trailing-lambda ban diagnostic
//      is absent (the absorption is the pinned defect).
// 
public class MockRT <: ForeignRuntime<MockRT> {
    public static func memberAccess(_: Extern<MockRT>, _: String): Extern<MockRT> { Extern<MockRT>(0) }
    public static func indexedAccess(_: Extern<MockRT>, _: Any): Extern<MockRT> { Extern<MockRT>(0) }
    public static func memberUpdate(_: Extern<MockRT>, _: String, _: Any): Unit {}
    public static func indexedUpdate(_: Extern<MockRT>, _: Any, _: Any): Unit {}
    public static func functionCall(_: Extern<MockRT>, _: Array<Any>): Extern<MockRT> { Extern<MockRT>(0) }
    public static func fromExtern<R>(h: Extern<MockRT>): R {
        match (None<R>) {
            case _: Option<Int64> => (Extern.getPayload(h) as R).getOrThrow()
            case _ => throw ExternConversionException("not implemented")
        }
    }
    public static func toExtern<R>(v: R): Extern<MockRT> { Extern<MockRT>(v) }
}

func vf(p: Int64, rest: Array<Extern<MockRT>>): Int64 { rest.size }

main(): Int64 {
    let n = vf(1) { => 2 }
    println("absorbed: rest.size=${n}")
    0
}
