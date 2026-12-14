// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: ./aux_p1.cj ./aux_p2.cj
// EXEC: %compiler %cmp_opt %compile_lib_opt aux_p1.cj -o libp1.%middle
// EXEC: %compiler %cmp_opt %compile_lib_opt --import-path . -L . -lp1 aux_p2.cj -o libp2.%middle
// EXEC: %compiler %cmp_opt %f --import-path . -L . -lp2 -lp1 -o %output
// EXEC: %run %run_opt %output 2>&1 | compare %f
// ASSERT: scan wild=42

import p2.*

main() {
    println("wild=${Aliased().extFn()}")
    0
}
