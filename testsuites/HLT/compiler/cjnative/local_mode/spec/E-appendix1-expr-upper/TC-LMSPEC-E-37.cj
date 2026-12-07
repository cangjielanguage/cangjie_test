/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f
// ASSERT: scan PASS-E-37

// TC-LMSPEC-E-37: A spawn body captures a Copyable @local? variable
// Intent: The spawn capture prohibition covers only variables that are non-Copyable and @local? or @local!; a Copyable Int64 @local? variable is exempt and may be captured and computed inside the thread. A regression that rejects Copyable captures turns this case red.
// Steps:
//   1. Declare: the spawn capture rule with the Copyable exemption; the body captures and adds inside spawn.
//   2. Trigger: n: Int64 @local? = 42; fut = spawn { n + 1 }; r = fut.get().
//   3. Assert: the run prints PASS-E-37 exactly when r == 43.

main(): Int64 {
    let n: Int64 @ local? = 42
    let fut = spawn { n + 1 }
    let r = fut.get()
    if (r == 43) {
        println("PASS-E-37")
    } else {
        println("BAD-E-37")
    }
    return 0
}
