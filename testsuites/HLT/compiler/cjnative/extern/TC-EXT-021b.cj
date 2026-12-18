/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan ambiguous

// TC-EXT-021b: constructor overloads rank by the same rule -- an Int64
// literal against Ctor(Int64)/Ctor(Extern) constructors is ambiguous
// Spec: TP 3.4 ("the same holds for methods, constructors ...");
//   s_matrix S-033.
// Intent: Ctor(1) with both constructors present fails as ambiguous.
//   Failure signal: a constructor selected silently.
class AmbRT <: ForeignRuntime<AmbRT> {
    public static func memberAccess(e: Extern<AmbRT>, field: String): Extern<AmbRT> { Extern<AmbRT>(0) }
    public static func indexedAccess(e: Extern<AmbRT>, i: Any): Extern<AmbRT> { Extern<AmbRT>(0) }
    public static func memberUpdate(e: Extern<AmbRT>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<AmbRT>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<AmbRT>, args: Array<Any>): Extern<AmbRT> { Extern<AmbRT>(0) }
    public static func fromExtern<R>(h: Extern<AmbRT>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<AmbRT> { Extern<AmbRT>(v) }
}

class Ctor {
    public init(p: Int64) {
    }
    public init(p: Extern<AmbRT>) {
    }
}

main(): Int64 {
    let c = Ctor(1)
    0
}
