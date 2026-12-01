/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// CT-VAR-029: a local that shares its name with the contract `variable` shadows it only
// inside its own lexical block. Once an inner block, `for` binding, lambda parameter,
// `match` case binding or `catch` binding leaves scope, the following gate token must be
// rewritten to the auxiliary slot again. Each case here keeps an unrelated global of the
// same name: if the shadow leaked past its block, the gate assignment would write that
// global instead of the auxiliary slot and `ensures` would fail.
// EXEC: %compiler %import-cangjie-stdx %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %set_stdx_path %run %run_opt %n.%suffix %run_utest_opt %run_args
import stdx.contract.macros.*

public var blockTotal: Int64 = 100
public var loopTotal: Int64 = 200
public var lambdaTotal: Int64 = 300
public var caseTotal: Int64 = 400
public var catchTotal: Int64 = 500

@Contract [
    variable blockTotal: Int64 = 0
    ensures blockTotal == 5
]
func innerBlockShadowEnd(seed: Int64): Unit {
    @ghost (
        if (true) {
            let blockTotal = seed
            if (blockTotal != 1) {
                throw Exception("inner block shadow was rewritten")
            }
        }
        blockTotal = 5
    )
}

@Contract [
    variable loopTotal: Int64 = 0
    ensures loopTotal == 3
]
func forBindingShadowEnd(): Unit {
    @ghost (
        for (loopTotal in 0..3) {
            if (loopTotal < 0) {
                throw Exception("for binding shadow was rewritten")
            }
        }
        loopTotal = 3
    )
}

@Contract [
    variable lambdaTotal: Int64 = 0
    ensures lambdaTotal == 2
]
func lambdaParamShadowEnd(): Unit {
    @ghost (
        let increment = {lambdaTotal: Int64 => lambdaTotal + 1}
        if (increment(1) != 2) {
            throw Exception("lambda parameter shadow was rewritten")
        }
        lambdaTotal = 2
    )
}

@Contract [
    variable caseTotal: Int64 = 0
    ensures caseTotal == 4
]
func caseBindingShadowEnd(option: Option<Int64>): Unit {
    @ghost (
        let picked = match (option) {
            case Some(caseTotal) => caseTotal
            case None => 0
        }
        if (picked != 1) {
            throw Exception("case binding shadow was rewritten")
        }
        caseTotal = 4
    )
}

@Contract [
    variable catchTotal: Int64 = 0
    ensures catchTotal == 6
]
func catchBindingShadowEnd(): Unit {
    @ghost (
        try {
            throw Exception("boom")
        } catch (catchTotal: Exception) {
            if (catchTotal.message != "boom") {
                throw Exception("catch binding shadow was rewritten")
            }
        }
        catchTotal = 6
    )
}

main() {
    innerBlockShadowEnd(1)
    forBindingShadowEnd()
    lambdaParamShadowEnd()
    caseBindingShadowEnd(Some(1))
    catchBindingShadowEnd()
    if (blockTotal != 100 || loopTotal != 200 || lambdaTotal != 300 ||
        caseTotal != 400 || catchTotal != 500) {
        throw Exception("a global was hijacked by a leaked shadow")
    }
    println("ok")
}
