/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output | compare %f
// ASSERT: scan 42

// Infer T from the trailing lambda and unwrap the implicitly constructed Some.
func identity<T>(fn: ?T): ?T { fn }

main() {
    let wrapped = identity { i: Int64 => i + 1 }
    if (let Some(fn) <- wrapped) {
        println(fn(41))
    }
}
