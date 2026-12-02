/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// CT-CLS-038: the generated constructor wrapper flags the exit-check region so a
// contract violation raised by its own `ensures`/`throws` checks is not treated as
// an exceptional exit (spec §3.3.2). The flag used to be reset only on the normal
// path, so a user `catch (e: Exception)` that swallowed the violation left it set
// and the next exception thrown by the body wrongly skipped the instance invariant
// and the `throws` dispatch. The flag is now reset in `finally`, and the escaping
// exception is recorded and compared by reference, so an exception thrown after the
// user swallowed a violation still takes the exceptional-exit path.
// EXEC: %compiler %import-cangjie-stdx %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %set_stdx_path %run %run_opt %n.%suffix %run_utest_opt %run_args
import stdx.contract.macros.*

var swallowInvEvaluations: Int64 = 0

func swallowInvTick(): Bool {
    swallowInvEvaluations += 1
    true
}

class ClsSwallowBoom <: Exception {
    public init() {
        super("boom")
    }
}

class ClsSwallowOtherBoom <: Exception {
    public init() {
        super("other")
    }
}

@Contract [
    invariant [tick] swallowInvTick()
]
class ClsCtorSwallowEnsures {
    var value: Int64 = 0

    @Contract [
        ensures [e] false
    ]
    init(earlyReturn: Bool) {
        try {
            if (earlyReturn) {
                return
            }
        } catch (e: Exception) {
            // Swallow the ensures violation raised by the generated exit check.
        }
        throw ClsSwallowBoom()
    }
}

class ClsCtorSwallowThrows {
    var value: Int64 = 0

    @Contract [
        throws [t] ClsSwallowBoom if true
    ]
    init(earlyReturn: Bool) {
        try {
            if (earlyReturn) {
                return
            }
        } catch (e: Exception) {
            // Swallow the throws violation raised by the generated exit check.
        }
        throw ClsSwallowOtherBoom()
    }
}

@Test
class Test {
    @TestCase
    func testCls038CtorExitViolationSwallowed() {
        // The invariant ran once before the exit check on the early return. The user
        // catch swallows the `ensures` violation, so the exception the body throws
        // afterwards is an exceptional exit and must run the invariant again.
        swallowInvEvaluations = 0
        var caughtBoom = false
        try {
            let _ = ClsCtorSwallowEnsures(true)
        } catch (e: ClsSwallowBoom) {
            caughtBoom = true
        }
        @Expect(caughtBoom, true)
        @Expect(swallowInvEvaluations, 2)

        // A swallowed `throws` violation must not suppress the `throws` dispatch for
        // the exception the body throws afterwards: the unexpected exception is
        // reported as a contract violation, not passed through raw.
        var caughtThrowsViolation = false
        var caughtRaw = false
        try {
            let _ = ClsCtorSwallowThrows(true)
        } catch (e: ContractCheckThrowsException) {
            caughtThrowsViolation = true
        } catch (e: ClsSwallowOtherBoom) {
            caughtRaw = true
        }
        @Expect(caughtThrowsViolation, true)
        @Expect(caughtRaw, false)
    }
}
