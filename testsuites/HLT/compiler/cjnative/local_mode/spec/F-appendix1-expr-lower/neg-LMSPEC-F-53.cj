/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan cannot capture @local? variable 'bq' in @~local lambda

// neg-LMSPEC-F-53: A lambda capturing @local? cannot fill a ~local function-type slot
// Intent: A lambda that captures a @local? non-Copyable variable becomes @local? as a whole, so assigning it to h: () -> Unit (a ~local function slot) must be rejected. A regression that ignores the capture-induced mode turns this case red.
// Steps:
//   1. Declare: the capture-induced lambda mode against a ~local function slot.
//   2. Trigger: f(bq: B @local?) declares let h: () -> Unit = { => bq.show() } and calls h(); main body empty.
//   3. Assert: compile-time rejection anchored on `cannot capture @local? variable 'bq' in @~local lambda` (compile stage).

class B {
    var v: Int64 = 0
    func show(this @local?): Unit { println("B") }
}
func f(bq: B @local?) {
    let h: () -> Unit = { => bq.show() }
    h()
}
main(): Int64 { 0 }

