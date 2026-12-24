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

// Control companion for issue #1715: an unqualified custom annotation @MyAnno
// before @M1 is skipped correctly both before and after the fix.

package u

import m.*
import p.*

@MyAnno
@M1
class C {}

main() {
    println("unqualified_ok")
    return 0
}

// ASSERT: scan unqualified_ok
