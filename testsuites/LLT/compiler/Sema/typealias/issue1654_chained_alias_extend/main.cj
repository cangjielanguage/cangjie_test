// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: ./aux_p1.cj ./aux_p3.cj
// EXEC: %compiler %cmp_opt %compile_lib_opt aux_p1.cj -o libp1.%middle
// EXEC: %compiler %cmp_opt %compile_lib_opt --import-path . -L . -lp1 aux_p3.cj -o libp3.%middle
// EXEC: %compiler %cmp_opt %f --import-path . -L . -lp3 -lp1 -o %output
// EXEC: %run %run_opt %output 2>&1 | compare %f
// ASSERT: scan chain=55

import p3.{T2, I1}

main() {
    println("chain=${T2().extFn()}")
    0
}
