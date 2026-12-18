/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt %f -o %output

// TC-EXT-040: a generic call whose converted lambda body joins ideal and
// concrete branch types is rejected by the AST validator -- the ideal-replace
// gate hides the node-level ideal types
// Spec: ARCH 4.1.2 (Any well-typed expression is accepted wherever
//   Extern<T> is expected + the ideal-replace paragraph with the
//   plain({ => 1 }, 2) worked example); the identical body compiles for a
//   plain () -> Int64 target; s_matrix S-017/S-018.
// Intent: Asserts the correct behavior: the valid program compiles (exit 0).
//   Failure signal: while the ideal-join gate bug (issues/extern/9) is
//   present, the compile is rejected with 'semantic error' and this case is
//   RED; it turns green once the fix lands.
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
