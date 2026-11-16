// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Regression for https://gitcode.com/Cangjie/cangjie_compiler/issues/1278
// `-O2` and `-O0` produce different results for the nested float comparisons
// `x < 1.0` / `x > 0.0` (in either nesting order). In the backend, the
// CJSimpleRangeAnalysis pass (enabled only via `--cangjie-pipeline` at -O2)
// models ordered float predicates as signed integer predicates and derives
// `x > 0.0` (or `x < 1.0`) to be always-false from `x < 1.0` (or `x > 0.0`)
// being true, which is wrong for the open interval `(0.0, 1.0)`. The pass must
// only apply the integer model when the compared value is proven to be
// integer-valued.

// EXEC: %compiler %cmp_opt %n.cj -O2 -o %n.%suffix
// EXEC: %run %run_opt %n.%suffix | compare %f
// ASSERT: scan-begin 33792.000000
// ASSERT: scan-next 33792.000000
// ASSERT: scan-next 1213.848285
// ASSERT: scan-next 1213.848285

func projectOrigin(x0: Float64, y0: Float64, z0: Float64, x1: Float64, y1: Float64, z1: Float64): Float64 {
    var f1: Float64 = x1 - x0
    var f3: Float64 = y1 - y0
    var f5: Float64 = z1 - z0
    var f6: Float64 = f3 * f3
    f6 = f6 + f1 * f1
    f6 = f6 + f5 * f5
    if (f6 <= 0.0f64) { return -1.0f64 }
    var f0: Float64 = -(x0 * f1 + y0 * f3 + z0 * f5)
    f0 = f0 / f6
    if (f0 < 1.0f64) {
        if (f0 > 0.0f64) {
            let px: Float64 = x0 + f1 * f0
            let py: Float64 = y0 + f3 * f0
            let pz: Float64 = z0 + f5 * f0
            var r: Float64 = px * px
            r = r + py * py
            r = r + pz * pz
            return r
        } else {
            var r: Float64 = x0 * x0
            r = r + y0 * y0
            r = r + z0 * z0
            return r
        }
    } else {
        var r: Float64 = x1 * x1
        r = r + y1 * y1
        r = r + z1 * z1
        return r
    }
}

func projectOriginReversed(x0: Float64, y0: Float64, z0: Float64, x1: Float64, y1: Float64, z1: Float64): Float64 {
    var f1: Float64 = x1 - x0
    var f3: Float64 = y1 - y0
    var f5: Float64 = z1 - z0
    var f6: Float64 = f3 * f3
    f6 = f6 + f1 * f1
    f6 = f6 + f5 * f5
    if (f6 <= 0.0f64) { return -1.0f64 }
    var f0: Float64 = -(x0 * f1 + y0 * f3 + z0 * f5)
    f0 = f0 / f6
    if (f0 > 0.0f64) {
        if (f0 < 1.0f64) {
            let px: Float64 = x0 + f1 * f0
            let py: Float64 = y0 + f3 * f0
            let pz: Float64 = z0 + f5 * f0
            var r: Float64 = px * px
            r = r + py * py
            r = r + pz * pz
            return r
        } else {
            var r: Float64 = x1 * x1
            r = r + y1 * y1
            r = r + z1 * z1
            return r
        }
    } else {
        var r: Float64 = x0 * x0
        r = r + y0 * y0
        r = r + z0 * z0
        return r
    }
}

main() {
    // f0 > 1.0, both nesting orders take the `|p1|^2` branch.
    println("${projectOrigin(8.25f64, -1381.0f64, 0.5f64, 32.0f64, -128.0f64, -128.0f64)}")
    println("${projectOriginReversed(8.25f64, -1381.0f64, 0.5f64, 32.0f64, -128.0f64, -128.0f64)}")
    // 0.0 < f0 < 1.0, both nesting orders take the projection-point branch.
    println("${projectOrigin(-37.0f64, 0.0f64, 4.25f64, 948.0f64, 5.25f64, 1917.0f64)}")
    println("${projectOriginReversed(-37.0f64, 0.0f64, 4.25f64, 948.0f64, 5.25f64, 1917.0f64)}")
}
