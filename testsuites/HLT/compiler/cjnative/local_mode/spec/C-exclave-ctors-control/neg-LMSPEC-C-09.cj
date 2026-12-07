/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f  2>&1 | compare %f
// ASSERT: scan no matching function declaration for function call

// neg-LMSPEC-C-09: A local? receiver calling a this @ local! method is rejected
// Intent: Pin that local? is not a submode of local! on the receiver axis — a local? instance cannot invoke a method requiring a local! receiver; acceptance turns this case red.
// Steps:
//   1. Declare: class W with gb(this @ local!), w0: W @~local, w1: W @local? = w0.
//   2. Trigger: w1.gb().
//   3. Assert: compile must fail, scan "no matching function declaration for function call".

class W {
    init(this @ ~local) {}
    init(this @ local!) { exclave { println("w-bang") } }
    func gb(this @ local!): Unit { println("gb") }
}

main(): Int64 {
    let w0: W @~local = W()
    let w1: W @local? = w0
    w1.gb()
    0
}
