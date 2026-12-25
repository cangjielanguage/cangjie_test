/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// Auxiliary source consumed via the dependence token of the activation-guard case.

// utc004_dpor_helper: DPOR-mode guard probe; compiled by the guard case, never executed standalone.

import std.sync.*
import stdx.unittest.concurrent.*

main() {
    let r = scenario("guard_dpor").mode(DPOR).iterations(10)
        .withState { => AtomicInt64(0) }
        .actor { c => c.fetchAdd(1) }
        .actor { c => c.fetchAdd(-1) }
        .verify { c => c.load() == 0 }
        .build().run()
    println("guard_passed=${r.passed}")
}
