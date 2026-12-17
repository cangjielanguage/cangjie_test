// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC: %compiler -O0 %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
ready
*/
// EXEC: %compiler -O2 %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
ready
*/
// EXEC: %compiler -O2 -g %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
ready
*/

var closure = holder()
const text = "ready"

func holder(): () -> String {
    const value = { => text }
    return value
}

main() {
    // Reading the non-scalar global constant is deferred until invocation.
    // Preserve the existing global order: closure first, then text.
    println(closure())
}
