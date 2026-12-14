// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: ./aux_p1.cj ./aux_p2.cj ./aux_p3.cj ./aux_wildcard.cj
// EXEC: %compiler %cmp_opt %compile_lib_opt aux_p1.cj -o libp1.%middle
// EXEC: %compiler %cmp_opt %compile_lib_opt --import-path . -L . -lp1 aux_p2.cj -o libp2.%middle
// EXEC: %compiler %cmp_opt %compile_lib_opt aux_p3.cj -o libp3.%middle
// EXEC-PIPE-1: %compiler %cmp_opt aux_wildcard.cj %f --import-path . -L . -lp2 -lp1 -lp3 -o %output 2>&1 | compare %f
// EXEC-PIPE-1: %compiler %cmp_opt %f aux_wildcard.cj --import-path . -L . -lp2 -lp1 -lp3 -o %output 2>&1 | compare %f
// ASSERT: scan 'extFn' is not a member of class 'Orig'

package client

import p2.{I1, make}
import p3.Aliased

main() {
    let _ = Aliased()
    println(make().extFn())
}
