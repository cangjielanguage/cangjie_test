// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// The CJSimpleRangeAnalysis pass (enabled only via `--cangjie-pipeline` at -O2)
// folded `(t + 1000000000.0) - 1000000000.0` into `t + 0.0`. For strict
// floating point this reassociation is unsound: double rounding makes
// `round(round(x + c1) + c2)` differ from `round(x + c1 + c2)`, so `-O2`
// changed observable results (the magnitude-1e9 chain maps 0.1 to exactly
// 0.1, losing the original 0.10000002384185791). The fold must only apply
// when it is provably exact (integer-valued base, bounded |constant|).

// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output 2>&1 | compare %f
// ASSERT: scan-begin false
// ASSERT: scan-next 23841857.904605

var gt: Float64 = 0.1

func project(t: Float64): Float64 {
    return (t + 1000000000.0) - 1000000000.0
}

main() {
    let r = project(gt)
    // Fixed compiler: `-O2` must preserve the exact `-O0` semantics below;
    // the unsound fold printed `true` and `0.000000` instead.
    println("${r == 0.1f64}")
    println("${(r - 0.1f64) * 1.0e15}")
}
