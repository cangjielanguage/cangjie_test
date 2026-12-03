/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f  2>&1 | compare %f
// ASSERT: scan exclave must be used in function

// neg-LMSPEC-C-17: An exclave body in a ~local constructor without qualifying parameters is rejected
// Intent: Pin that a constructor qualifies for an exclave only via a local!/local? this mode or a non-Copyable local! parameter — init(this @ ~local) with neither and an exclave body fails to compile; acceptance turns this case red.
// Steps:
//   1. Declare: class W with a parameterless init(this @ ~local) whose body is an exclave, alongside a legal local! ctor.
//   2. Trigger: the ~local constructor declaration itself, compiled.
//   3. Assert: compile must fail, scan "exclave must be used in function".

class W {
    var n: Int64
    init(this @ ~local) {
        exclave {
            this.n = 1
        }
    }
    init(this @ local!, t: Int64) { exclave { this.n = t } }
}

main(): Int64 {
    let w: W @~local = W()
    println("w.n=${w.n}")
    0
}
