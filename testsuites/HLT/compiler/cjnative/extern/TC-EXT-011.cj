/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f
// ASSERT: scan-1 caught:ExternMemberAccessException
// ASSERT: scan-1 toString:ExternMemberAccessException

// TC-EXT-011: exceptions thrown by runtime functions propagate out of the
// dynamic operation UNCHANGED (same type), and toString starts with the
// class name
// Spec: TP 3.1 ("Exceptions thrown by the runtime functions propagate out of
//   the operation that called them unchanged"; toString paragraph);
//   s_matrix S-007/S-008.
// Intent: a memberAccess throwing ExternMemberAccessException("boom") is
//   caught OUTSIDE as exactly that type, and its toString starts with the
//   class name. Failure signal: a wrapped/retyped exception.
class EthRT <: ForeignRuntime<EthRT> {
    public static func memberAccess(e: Extern<EthRT>, field: String): Extern<EthRT> {
        throw ExternMemberAccessException("boom")
    }
    public static func indexedAccess(e: Extern<EthRT>, i: Any): Extern<EthRT> { Extern<EthRT>(0) }
    public static func memberUpdate(e: Extern<EthRT>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<EthRT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<EthRT>, args: Array<Any>): Extern<EthRT> { Extern<EthRT>(0) }
    public static func fromExtern<R>(h: Extern<EthRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<EthRT> { Extern<EthRT>(v) }
}

main(): Int64 {
    let e = EthRT.toExtern<Int64>(0)
    try {
        let _ = e.f
    } catch (x: ExternMemberAccessException) {
        println("caught:ExternMemberAccessException")
        println("toString:${x.toString()}")
    }
    0
}
