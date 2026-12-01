/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// CT-VAR-027: a local declared inside an emitted `@ghost` gate shadows the contract
// `variable` of the same name from its declaration point onwards. Reads and writes of
// that name must stay on the local instead of being rewritten to the auxiliary slot,
// otherwise the ghost code observes and updates the wrong value (audit report review).
// Every function keeps the auxiliary variable untouched, so `ensures count == <init>`
// fails if any occurrence is hijacked.
// EXEC: %compiler %import-cangjie-stdx %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %set_stdx_path %run %run_opt %n.%suffix %run_utest_opt %run_args
import stdx.contract.macros.*

@Contract [
    variable count: Int64 = 0
    ensures count == 0
]
func gateShadowLet(): Unit {
    @ghost (
        var count = 41
        count = count + 1
        if (count != 42) {
            throw Exception("ghost let shadow was rewritten to the auxiliary slot")
        }
    )
}

@Contract [
    variable count: Int64 = 0
    ensures count == 0
]
func gateShadowLambda(): Unit {
    @ghost (
        let increment = {count: Int64 => count + 1}
        if (increment(1) != 2) {
            throw Exception("ghost lambda parameter shadow was rewritten")
        }
    )
}

@Contract [
    variable count: Int64 = 0
    ensures count == 0
]
func gateShadowForBinding(): Unit {
    @ghost (
        var total = 0
        for (count in 0..3) {
            total = total + count
        }
        if (total != 3) {
            throw Exception("ghost for binding shadow was rewritten")
        }
    )
}

@Contract [
    variable count: Int64 = 7
    ensures count == 7
]
func gateShadowInterpolation(): Unit {
    @ghost (
        let count = 41
        let text = "${count}"
        if (text != "41") {
            throw Exception("ghost interpolation read the auxiliary slot")
        }
    )
}

@Contract [
    variable count: Int64 = 1
    ensures count == 1
]
func gateShadowDestructuring(): Unit {
    @ghost (
        let (count, other) = (41, 1)
        if (count + other != 42) {
            throw Exception("ghost destructuring shadow was rewritten")
        }
    )
}

main() {
    gateShadowLet()
    gateShadowLambda()
    gateShadowForBinding()
    gateShadowInterpolation()
    gateShadowDestructuring()
    println("ok")
}
