/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// Regression for https://gitcode.com/Cangjie/cangjie_compiler/issues/1476
// ReachingDefinitionAnalysis did not treat VARRAY_SET (an element write to a
// struct's VArray member through a reference) as a write to the struct, so
// RedundantLoadElimination reused the pre-write struct value for the later
// copy `let snap = w`, and at -O2/-Os/-Oz snap0 printed 10 instead of 20.
// NOTE: this testcase fails on SDKs without the fix (O2 prints snap0=10).
// The fix landed in cangjie_compiler main (33523561) on 2026-12-19.
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args 2>&1 | compare %f
// ASSERT: scan w0=20, snap0=20

struct Packet {
    var data: VArray<Int64, $4> = [10, 20, 30, 40]
}

func peek0(p: Packet): Int64 {
    p.data[0]
}

main() {
    var w = Packet()
    w.data[0] += peek0(w)
    let snap = w
    println("w0=${w.data[0]}, snap0=${snap.data[0]}")
}
