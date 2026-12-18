/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan-1 type arguments are not allowed on a dynamic member access of 'Extern'

import std.sync.*

// TC-EXT-S1V02: seat-1 variant -- the synchronized-mutex desugar clones the typed dynamic member access,
// CloneMemberAccess zeroes the angle positions, and the type-argument ban
// diagnostic ICEs on the zero range
// Spec: ARCH 4.4 (sema_extern_member_type_arguments range from the node's
//   angle positions); seat 1 (issues/extern/1) canonical face.
// Intent: Asserts the correct behavior: the canonical diagnostic the single form
//   prints fires here too (exit code 1, no ICE).
//   Failure signal: when the clone carries its angle positions (or the
//   diagnostic falls back to the node range), the ICE disappears, the exit
//   code becomes 1, and this case turns red -- then flip or retire it.
// Steps:
//   1. Declare: a runtime and a dynamic member access WITH type arguments
//      reached through the syncmutex desugar path.
//   2. Trigger: the construct whose cloned scrutinee/target hits the
//      dynamic-extern type-argument ban.
//   3. Assert: compilation fails with exit code 1 and the canonical
//      diagnostic (the ICE instead of the diagnostic was the pinned defect).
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
    let e = MockRT.toExtern<Int64>(5)
    synchronized(e.f<Int64>) {
        0
    }
    0
}
