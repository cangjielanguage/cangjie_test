/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan no matching function declaration for function call 'ov'

// TC-EXT-REG-1988: a direct lambda argument against ov(Any)/ov(Extern<RT>) candidates must
// be ranked (Extern is more specific than Any per the containment rule) -- the
// filter drops the Extern candidate and Any wins silently
// Spec: dev-guide function_overloading.md (f callable whenever g callable, not
//   vice versa => f more specific); ARCH 3.2.1 (k(1)/m(1) calibrated examples).
// Intent: Pins the FIXED behavior: the call is ranked and fails as ambiguous or
//   selects Extern with a visible conversion. Currently EXCLUDED from runs
//   (silent acceptance reproduces).
// Steps:
//   1. Declare: ov(p: Any) and ov(p: Extern<RT>) overloads.
//   2. Trigger: ov with a direct lambda argument.
//   3. Assert: compilation fails with the ambiguity diagnostic.
// 
// Issue: https://gitcode.com/Cangjie/cangjie_compiler/issues/1988 (open)
// Reg: 回归席——本目录为 gitcode 上游 issue 回归套；关闭后从屏蔽列表摘除并保持常绿
// 

// TC-EXT-038: a direct lambda argument drops the Extern candidate from the
// overload set, so only the () -> Any candidate is checked and wins silently
// Spec: ARCH 3.2.1 ranking rule (ambiguous when one candidate needs a
//   conversion, the other does not, and neither is more specific); TP 3.4;
//   s_matrix S-031 adjacent.
// Intent: Pins the OBSERVED acceptance: ov({ => ... }) with ov(Any) and
//   ov(Extern<RT>) candidates compiles via the Any candidate alone. Failure
//   signal: when SyntaxFilterCandidates keeps the Extern candidate, the
//   call fails (ambiguity or no-match) and this case turns red -- then flip
//   or retire it.
// Steps:
//   1. Declare: ov(p: Any) and ov(p: Extern<RT>) overloads.
//   2. Trigger: ov with a direct zero-param lambda argument.
//   3. Assert: compilation succeeds and the no-match diagnostic is absent
//      (the silent win is the pinned defect).
// 
class MockRT <: ForeignRuntime<MockRT> {
    public static func memberAccess(e: Extern<MockRT>, field: String): Extern<MockRT> {
        match (field) {
            case "id" => Extern<MockRT>((Extern.getPayload(e) as Int64).getOrThrow() + 1)
            case _ => throw ExternMemberAccessException("memberAccess not implemented")
        }
    }
    public static func indexedAccess(_: Extern<MockRT>, _: Any): Extern<MockRT> {
        throw ExternIndexedAccessException("not implemented")
    }
    public static func memberUpdate(_: Extern<MockRT>, _: String, _: Any): Unit {
        throw ExternMemberAccessException("not implemented")
    }
    public static func indexedUpdate(_: Extern<MockRT>, _: Any, _: Any): Unit {
        throw ExternIndexedAccessException("not implemented")
    }
    public static func functionCall(e: Extern<MockRT>, args: Array<Any>): Extern<MockRT> {
        Extern<MockRT>((Extern.getPayload(e) as Int64).getOrThrow() + args.size)
    }
    public static func fromExtern<R>(h: Extern<MockRT>): R {
        match (None<R>) {
            case _: Option<Int64> => (Extern.getPayload(h) as R).getOrThrow()
            case _ => throw ExternConversionException("not implemented")
        }
    }
    public static func toExtern<R>(v: R): Extern<MockRT> { Extern<MockRT>(v) }
}
func ov(p: () -> Any): Int64 { 3 }
func ov(p: Extern<MockRT>): Int64 { 1 }
main(): Int64 { println(ov({ => 1 })); 0 }
