/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f 2>&1 | compare %f
// ASSERT: scan cannot specify mode for non constructor call

// TC-EXT-REG-1972: a modal annotation on a dynamic extern call argument must report the
// postfix-modal diagnostic -- dynamic calls currently skip PostCheckCallExpr
// Spec: TP 3.2 (dynamic calls behave like the static calls they desugar to);
//   requires --experimental --enable-local-mode; s_matrix S-011 adjacent.
// Intent: Pins the FIXED behavior: the modal-annotated dynamic call fails with the
//   postfix-modal diagnostic. Currently EXCLUDED from runs (silent acceptance
//   reproduces).
// Steps:
//   1. Declare: a runtime and a dynamic call with a modal-annotated argument.
//   2. Trigger: the dynamic call with the local-mode flags.
//   3. Assert: compilation fails with the postfix-modal diagnostic.
// 
// Issue: https://gitcode.com/Cangjie/cangjie_compiler/issues/1972 (open)
// Reg: 回归席——本目录为 gitcode 上游 issue 回归套；关闭后从屏蔽列表摘除并保持常绿
// 

// TC-EXT-037: dynamic extern calls skip the postfix-modal rule that every
// static call path enforces -- a modal annotation on a dynamic call argument
// is silently accepted
// Spec: TP 3.2 (dynamic calls must behave like the hand-written static
//   calls they desugar to); ARCH 4.1.3 (ChkExternCall path); s_matrix
//   S-011 adjacent. Requires --experimental --enable-local-mode.
// Intent: Pins the OBSERVED acceptance: the modal-annotated dynamic call
//   compiles (exit 0) without the postfix-modal diagnostic a static call
//   would report. Failure signal: when ChkExternCall runs
//   PostCheckCallExpr, the compile fails with the diagnostic and this case
//   turns red -- then flip or retire it.
// Steps:
//   1. Declare: a runtime and a dynamic call whose argument carries a
//      postfix modal annotation.
//   2. Trigger: the dynamic call with --experimental --enable-local-mode.
//   3. Assert: compilation succeeds and the output does NOT contain the
//      postfix-modal diagnostic (the acceptance is the pinned defect).
// 
public class MockRT <: ForeignRuntime<MockRT> {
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

main(): Int64 {
    let h = MockRT.toExtern<Int64>(5)
    if (true) {
        h(1) @local!
    }
    0
}
