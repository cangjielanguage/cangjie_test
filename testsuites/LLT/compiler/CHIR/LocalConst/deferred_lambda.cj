// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args

// Constructing the outer closure and returning the inner one must not
// evaluate the inner body while the global variable is being initialized.
var callback = makeCallback()

const func makeCallback(): (Int64) -> Int64 {
    const add = { x: Int64 => x + 7 }
    // Following the deferred call to makeCallback during initialization would create a false cycle.
    const make = { => { x: Int64 =>
        if (x == 0) { add(0) } else { makeCallback()(x - 1) + 1 }
    } }
    const result = make()
    return result
}

main(): Int64 {
    if (callback(1) != 8) { return 1 }
    return 0
}
