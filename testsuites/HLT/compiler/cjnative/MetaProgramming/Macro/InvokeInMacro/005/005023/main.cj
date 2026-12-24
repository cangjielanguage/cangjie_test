/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 2
// DEPENDENCE: p.cj m.cj
// EXEC: %compiler %compile_lib_opt p.cj -o libp.%middle
// EXEC: %compiler %cmp_macro m.cj
// EXEC: %run_macro %compiler %cmp_opt %f -L. -lp -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_macro_opt %run_args 2>&1 | compare %f

// Regression guard for issue #1715: the nested macro @M2 must skip the
// qualified custom annotation @p.MyAnno instead of treating its '.' as an
// expression, so the consumer compiles and runs normally.

package u

import m.*
import p

@p.MyAnno
@M1
class C {}

main() {
    println("qualified_ok")
    return 0
}

// ASSERT: scan qualified_ok
