/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f 2>&1 | compare %f
// ASSERT: scan-1 cannot specify mode for non constructor call

// TC-EXT-037: dynamic extern calls skip the postfix-modal rule that every
// static call path enforces -- a modal annotation on a dynamic call argument
// is silently accepted
// Spec: TP 3.2 (dynamic calls must behave like the hand-written static
//   calls they desugar to); ARCH 4.1.3 (ChkExternCall path); s_matrix
//   S-011 adjacent. Requires --experimental --enable-local-mode.
// Intent: Asserts the correct behavior: the postfix-modal diagnostic fires for
//   the dynamic call exactly as it would for a static call. Failure signal:
//   while the PostCheckCallExpr skip bug (issues/extern/6) is present, the
//   call compiles silently and this case is RED; it turns green once the
//   fix lands.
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
