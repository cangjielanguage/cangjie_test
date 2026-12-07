/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// CT-VAR-028: only the exact gate emitted by the body macros
// (`if (_contract_gateEnabled()) { ... }`) marks contract code. Business code that
// merely calls the exported marker in another shape must not turn its following block
// into a ghost gate, otherwise locals of the same name are rewritten to the auxiliary
// slot and the contract result changes (audit report review). Each function keeps the
// auxiliary variable untouched, so `ensures x == 0` fails if a block is misrecognized.
// EXEC: %compiler %import-cangjie-stdx %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %set_stdx_path %run %run_opt %n.%suffix %run_utest_opt %run_args
import stdx.contract.macros.*

@Contract [
    variable x: Int64 = 0
    ensures x == 0
]
func businessCachedGate(): Int64 {
    let enabled = _contract_gateEnabled()
    var x = 5
    if (enabled) {
        x += 1
    }
    x
}

@Contract [
    variable x: Int64 = 0
    ensures x == 0
]
func businessGuardCall(flag: Bool): Int64 {
    var x = 5
    if (_contract_gateEnabled() && flag) {
        x += 1
    }
    x
}

@Contract [
    variable x: Int64 = 0
    ensures x == 0
]
func businessWhileGate(): Int64 {
    var x = 5
    var rounds = 0
    while (_contract_gateEnabled() && rounds < 1) {
        x += 1
        rounds += 1
    }
    x
}

main() {
    let cached = businessCachedGate()
    if (cached != 5 && cached != 6) {
        throw Exception("business block after a cached gate call was rewritten")
    }
    let guarded = businessGuardCall(true)
    if (guarded != 5 && guarded != 6) {
        throw Exception("business block with a compound gate call was rewritten")
    }
    let looped = businessWhileGate()
    if (looped != 5 && looped != 6) {
        throw Exception("business while block with a gate call was rewritten")
    }
    println("ok")
}
