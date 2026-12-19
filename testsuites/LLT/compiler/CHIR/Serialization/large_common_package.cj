// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: generate_large_common.py
// EXEC: %python generate_large_common.py
// EXEC: %compiler %cmp_opt --experimental --output-type=chir common/package.cj --output-dir common -o large.chir
// EXEC: %compiler %cmp_opt --experimental %f --common-part-cjo=common/largeroundtrip.cjo --common-part-chir=common/large.chir -o %output
// EXEC: %run %output | compare %f
// ASSERT: scan-full large-common=ok\n

package largeroundtrip
main(): Int64 {
    let first = Item0(3, 2)
    let last = Item1999(43, 1)
    if (first.sum() != 5 || first.difference() != 1) { return 1 }
    if (last.sum() != 44 || last.difference() != 42) { return 2 }
    println("large-common=ok")
    return 0
}
