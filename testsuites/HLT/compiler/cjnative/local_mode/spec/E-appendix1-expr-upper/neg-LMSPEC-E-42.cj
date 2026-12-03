/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output  2>&1 | compare %f
// ASSERT: scan cannot access local variable

// neg-LMSPEC-E-42: A spawn body capturing a @local? this receiver is rejected
// Intent: Inside a this @ local? member function, this is a @local? value declared outside the spawn body, so referencing this.v inside the body must be rejected. A regression that skips checking this in spawn capture turns this case red.
// Steps:
//   1. Declare: the spawn capture ban over a @local? this receiver.
//   2. Trigger: class H with init(this @ local?) and func m(this @ local?) building fut = spawn { let _ = this.v; 1 }; main binds h: H @local? = H() and returns h.m().
//   3. Assert: compile-time rejection anchored on `cannot access local variable` (compile stage).

class H {
    var v: Int64
    init(this @ ~local) { v = 1 }
    init(this @ local?) { exclave { v = 2 } }
    func m(this @ local?): Int64 {
        let fut = spawn { let _ = this.v; 1 }
        return fut.get()
    }
}

main(): Int64 {
    let h: H @ local? = H()
    return h.m()
}
