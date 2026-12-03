/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 2
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan extra argument given for parameter list

// TC-TLO-149: Named param can't use variadic sugar — Option element type
// Intent: Pin that variadic array collection only applies to the last NON-named Array param — with fns!: Array<?F>, even with Option-wrapped element types the second argument is extra. Named param allowed to collect variadically fails the case.
// Steps:
//   1. Declare: v(fns!: Array<?(Int64)->Int64>) (named param, elements Option-wrapped function types).
//   2. Trigger: v(fns: { i => i }, { i => i }) compile.
//   3. Assert: compile fails, reporting extra argument given for parameter list (second argument has no param to land).

func v(fns!: Array<?(Int64) -> Int64>): Int64 {
    var s = 0
    for (f in fns) {
        if (let Some(g) <- f) { s += g(1) } else { s += -100 }
    }
    return s
}
main() {
    let r = v(fns: { i => i }, { i => i })
    println(r)
}
