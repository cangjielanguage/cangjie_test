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
// ASSERT: scan PASS-E-23

// TC-LMSPEC-E-23: A try value reads as the LUB of try-body and catch-body tail modes
// Intent: When a try expression's value is read, its mode is the least upper bound of the b1/b2 tail modes: LUB(~local, internal @local!) = @local?, so the try value binds to an @local? slot. A regression that mis-types the try value turns this case red.
// Steps:
//   1. Declare: whole-try mode = b1/b2 tail LUB; the body binds the try value to an @local? slot.
//   2. Trigger: x: C @local! = C() @local!; r = try { C() } catch (_: Exception) { x }; q: C @local? = r.
//   3. Assert: the run prints PASS-E-23 exactly when q.v >= 1.

class C {
    var v: Int64
    init(this @ ~local) { v = 1 }
    init(this @ local!) { exclave { v = 7 } }
}

main(): Int64 {
    let x: C @ local! = C() @ local!
    let r = try { C() } catch (_: Exception) { x }
    let q: C @ local? = r
    if (q.v >= 1) {
        println("PASS-E-23")
    } else {
        println("BAD-E-23")
    }
    return 0
}
