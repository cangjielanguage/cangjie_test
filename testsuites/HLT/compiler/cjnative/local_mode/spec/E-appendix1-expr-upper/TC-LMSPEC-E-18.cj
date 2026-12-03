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
// ASSERT: scan PASS-E-18

// TC-LMSPEC-E-18: An enum-pattern associated value keeps the instance's @local? mode
// Intent: Destructuring a @local? enum instance with Payload.P(c) binds the associated value c as @local?, so c passes to a sinkQ(c: C @local?) parameter. A regression that degrades or upgrades the associated-value binding turns this case red.
// Steps:
//   1. Declare: the enum-pattern associated-value mode law; the body selects the constructor branch at runtime and sinks the bound value.
//   2. Trigger: en: Payload @local? = if (args.size > 0) { Payload.Empty } else { Payload.P(C()) }; match en { case Payload.P(c) => sinkQ(c) (expect c.v=1); case Payload.Empty => 0 }; running with no arguments reaches the P arm.
//   3. Assert: the run prints PASS-E-18 exactly when the match result == 1.

class C {
    var v: Int64
    init(this @ ~local) { v = 1 }
    init(this @ local!) { exclave { v = 7 } }
}

enum Payload {
    P(C) | Empty
}

func sinkQ(c: C @ local?): Int64 { return c.v }

main(args: Array<String>): Int64 {
    let flag = args.size > 0
    let en: Payload @ local? = if (flag) { Payload.Empty } else { Payload.P(C()) }
    let r = match (en) {
        case Payload.P(c) => sinkQ(c)
        case Payload.Empty => 0
    }
    if (r == 1) {
        println("PASS-E-18")
    } else {
        println("BAD-E-18")
    }
    return 0
}
