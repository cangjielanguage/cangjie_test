/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan lambda capturing mutable variables needs to be called directly

// TC-TLO-303: Var-capturing trailing lambda as argument negative
// Intent: Pin that lambdas capturing mutable variables cannot be arguments — trailing arguments are equally bound by the closure rule. Accepted = closure rule loosened, failing the case.
// Steps:
//   1. Declare: var x = 1; t(fn: ?()->Int64) unwraps g() else -1.
//   2. Trigger: trailing t { => x } — the lambda body captures var x.
//   3. Assert: scan "lambda capturing mutable variables needs to be called directly".

main() {
    var x = 1
    func t(fn: ?()->Int64): Int64 {
        if (let Some(g) <- fn) { g() } else { -1 }
    }
    let r = t { => x }
    println(r)
}
