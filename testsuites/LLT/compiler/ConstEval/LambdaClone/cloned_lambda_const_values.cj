// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: check_lambda_clone_metadata.py
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f
// EXEC: %compiler %cmp_opt -O2 -g %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f
// (DEBUG_OPTION) EXEC: %compiler %cmp_opt -O2 --dump-chir --dump-ir %f -o %output
// (DEBUG_OPTION) EXEC: %python check_lambda_clone_metadata.py constants %n
// ASSERT: scan-full 82\n3\n28\n12\n

// Cover cloned nested lambdas, multiple nesting levels and captured constants.
const func fact(n: Int64): Int64 {
    if (n <= 1) { 1 } else { n * fact(n - 1) }
}
const func access(): Int64 {
    let arr: VArray<Int64, $3> = [1, 2, 3]
    arr[fact(2)]
}
const TRIGGER: Int64 = ({ =>
    let inner = { => 41 }
    inner() + inner()
})()
const Y: Int64 = access()
const DEEP: Int64 = ({ =>
    let middle = { =>
        let leaf = { => 7 }
        leaf() + leaf()
    }
    middle() + middle()
})()
const CAPTURED: Int64 = ({ =>
    let base = 5
    let inner = { => base + 1 }
    inner() + inner()
})()
main(): Int64 {
    println(TRIGGER)
    println(Y)
    println(DEEP)
    println(CAPTURED)
    return 0
}
