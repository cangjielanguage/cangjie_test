/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 2
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output | compare %f
// ASSERT: scan select default

// TC-TLO-142: Generic-class method trailing
// Intent: Pin the generic-class method shape — Select<R> instance method otherwise(fn: ()->R): R usable with trailing. Rejected fails the case.
// Steps:
//   1. Declare: class Select<R> with otherwise(fn: () -> R) returning fn().
//   2. Trigger: Select<Unit>().otherwise { println("select default") }.
//   3. Assert: scan "select default".

class Select<R> {
    public func otherwise(fn: () -> R): R {
        fn()
    }
}
main() {
    Select<Unit>().otherwise {
        println("select default")
    }
}
