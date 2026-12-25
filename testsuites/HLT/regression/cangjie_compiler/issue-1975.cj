/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt %f -o %output

// TC-EXT-REG-1975: a generic call whose converted lambda body joins ideal and concrete
// branch types must compile -- currently the ASTTypeValidator rejects the valid
// program (false positive)
// Spec: ARCH 4.1.2 (Any well-typed expression accepted wherever Extern<T> is
//   expected; the ideal-replace worked example plain({ => 1 }, 2)); the identical
//   body compiles for a plain () -> Int64 target.
// Intent: Pins the FIXED behavior: the program compiles (exit 0). Currently
//   EXCLUDED from runs (the false positive reproduces).
// Steps:
//   1. Declare: a generic function taking an Extern target and a mixed-branch
//      lambda.
//   2. Trigger: the converted lambda argument call.
//   3. Assert: compilation succeeds (exit 0).
// 
// Issue: https://gitcode.com/Cangjie/cangjie_compiler/issues/1975 (open)
// Reg: 回归席——本目录为 gitcode 上游 issue 回归套；关闭后从屏蔽列表摘除并保持常绿
// 

// TC-EXT-040: a generic call whose converted lambda body joins ideal and
// concrete branch types is rejected by the AST validator -- the ideal-replace
// gate hides the node-level ideal types
// Spec: ARCH 4.1.2 (Any well-typed expression is accepted wherever
//   Extern<T> is expected + the ideal-replace paragraph with the
//   plain({ => 1 }, 2) worked example); the identical body compiles for a
//   plain () -> Int64 target; s_matrix S-017/S-018.
// Intent: Pins the OBSERVED rejection: the valid program fails with
//   'semantic error' (exit 1). Failure signal: when the second Check
//   resolves the joined literals, the compile succeeds and this case turns
//   red -- then flip or retire it.
// Steps:
//   1. Declare: a generic function taking an Extern target and a lambda
//      whose body mixes a literal branch with a typed branch.
//   2. Trigger: call it with the converted lambda argument.
//   3. Assert: compilation fails with the semantic error diagnostic
//      (the false positive is the pinned defect).
// 
class MockRT <: ForeignRuntime<MockRT> {
    public static func memberAccess(e: Extern<MockRT>, field: String): Extern<MockRT> { e }
    public static func indexedAccess(e: Extern<MockRT>, i: Any): Extern<MockRT> { e }
    public static func memberUpdate(e: Extern<MockRT>, field: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<MockRT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<MockRT>, args: Array<Any>): Extern<MockRT> { e }
    public static func fromExtern<R>(h: Extern<MockRT>): R { throw ExternConversionException("no") }
    public static func toExtern<R>(v: R): Extern<MockRT> { Extern<MockRT>(v) }
}

func plain<T>(p: Extern<MockRT>, x: T): T { x }

var b = true

main(): Int64 {
    let y: Int64 = 7
    let r = plain({ => if (b) { 1 } else { y } }, 2)
    let _ = r
    0
}
