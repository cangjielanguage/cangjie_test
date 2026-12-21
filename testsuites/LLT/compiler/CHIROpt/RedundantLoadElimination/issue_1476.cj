/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// Regression for cangjie_compiler #1476: VArray 写入后冗余加载复用旧值.
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// EXEC: %run %output | compare %f
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// EXEC: %run %output | compare %f
// ASSERT: scan-full w0=20, snap0=20\n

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
