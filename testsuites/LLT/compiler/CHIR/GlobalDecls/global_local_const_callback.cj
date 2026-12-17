// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC: %compiler -O0 %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
7
*/
// EXEC: %compiler -O2 %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
7
*/
// EXEC: %compiler -O2 -g %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args | compare %f
/* SCAN
7
*/

var closure = holder()

const func invoke(callback: () -> Int64): Int64 { return callback() }

func holder(): () -> Int64 {
    const base = { => 7 }
    // This callback runs during initialization, so its read of base must
    // remain a dependency of value, unlike the direct lambda below.
    const value = invoke({ => base() })
    const result = ({ => value })
    return result
}

main() {
    println(closure())
}
