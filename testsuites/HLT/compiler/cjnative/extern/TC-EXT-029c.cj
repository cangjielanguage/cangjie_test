/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan global/static variable 'answer' is used before initialization

// TC-EXT-029c: the implicit runtime calls fired by early global initializers
// read globals declared LATER -- the initialization-order check reports
// "global/static variable 'answer' is used before initialization"
// Spec: TP 3.9 initialization-order paragraph; ARCH 4.3.1 (the second
//   CheckGlobalVarInitialization run); s_matrix S-082 (dev canonical shape:
//   globalInitializationNegative.cj).
// Intent: the converting globals precede the answer declaration while the
//   runtime's toExtern reads answer -- the init-order diagnostic fires.
//   Failure signal: acceptance or a missing report.

var source = Extern<GR2>(0)
var converted: Extern<GR2> = 1

let answer = 42

class GR2 <: ForeignRuntime<GR2> {
    public static func memberAccess(e: Extern<GR2>, field: String): Extern<GR2> {
        Extern<GR2>(answer)
    }
    public static func indexedAccess(e: Extern<GR2>, i: Any): Extern<GR2> { Extern<GR2>(0) }
    public static func memberUpdate(e: Extern<GR2>, f: String, v: Any): Unit { }
    public static func indexedUpdate(e: Extern<GR2>, i: Any, v: Any): Unit { }
    public static func functionCall(e: Extern<GR2>, args: Array<Any>): Extern<GR2> { Extern<GR2>(0) }
    public static func fromExtern<R>(h: Extern<GR2>): R { (Extern.getPayload(h) as R).getOrThrow() }
    public static func toExtern<R>(v: R): Extern<GR2> {
        Extern<GR2>(answer)
    }
}

main(): Int64 {
    0
}
