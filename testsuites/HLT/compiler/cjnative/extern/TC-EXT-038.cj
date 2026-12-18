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

// TC-EXT-038: a direct lambda argument against ov(() -> Any) / ov(Extern<RT>)
// overloads resolves to NO candidate -- the bare lambda's function type
// matches neither parameter (the () -> Any candidate is not callable and the
// Extern candidate does not take part), so the call fails with the canonical
// no-match diagnostic listing both candidates
// Spec: TP 3.4 (overload resolution on Extern parameters); TP 3.3 rejected
//   list; s_matrix S-031 adjacent.
// Intent: ov({ => 1 }) fails with the no-match diagnostic naming 'ov' and
//   listing both candidates -- no candidate silently wins. Failure signal:
//   the call resolving to any single candidate, or a missing diagnostic.
// Steps:
//   1. Declare: ov(p: () -> Any) and ov(p: Extern<MockRT>) overloads.
//   2. Trigger: ov with a direct zero-param lambda argument.
//   3. Assert: the no-match diagnostic fires with both candidates listed.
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
