/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output | compare %f
// ASSERT: scan 103 11

// TC-TLO-150: Non-variadic match preferred over variadic — Option element type
// Intent: Pin that non-variadic match is preferred and variadic collection is tried only when no non-variadic match exists — single-lambda trailing with non-variadic o(?F) and variadic o(Array<?F>) coexisting picks the non-variadic Option version; only when the argument count exceeds the non-variadic params does it fall to variadic collection. Wrong arm fails the case.
// Steps:
//   1. Declare: o(fn: ?(Int64)->Int64) (non-variadic Option version, unwrap Some(g) return g(2) + 100 else -1) and o(fns: Array<?(Int64)->Int64>) (variadic, per-element unwrap summing g(1), unwrap-fail adds -100) coexisting.
//   2. Trigger: single-lambda trailing o { i => i + 1 } (expect 103 — variadic would give 1); two args o({ i => i }, { i => i * 10 }) (expect 11 — falls to variadic, each Some-wrapped).
//   3. Assert: scan "103 11" — marker values differ per arm; priority flip flips the values.

func o(fn: ?(Int64) -> Int64): Int64 {
    if (let Some(g) <- fn) { return g(2) + 100 }
    return -1
}
func o(fns: Array<?(Int64) -> Int64>): Int64 {
    var s = 0
    for (f in fns) {
        if (let Some(g) <- f) { s += g(1) } else { s += -100 }
    }
    return s
}
main() {
    let r1 = o { i => i + 1 }
    let r2 = o({ i => i }, { i => i * 10 })
    println("${r1} ${r2}")
}
