/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// CT-CLS-037: a constructor's own `ensures`/`throws` violation is a contract
// violation, not an exceptional exit (spec §3.3.2). Such a violation used to
// fall into the generated wrapper catch and re-run the instance invariant, so
// the invariant was evaluated twice on that path (once on the normal exit,
// before `ensures`, and again in the catch). Observable when the invariant has
// side effects, and it could even replace the reported contract exception.
// The exceptional-exit invariant must still run for exceptions thrown by the
// business body, including nested contract-checked calls and `@contractAssert`.
// EXEC: %compiler %import-cangjie-stdx %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %set_stdx_path %run %run_opt %n.%suffix %run_utest_opt %run_args
import stdx.contract.macros.*

var ctorInvEvaluations: Int64 = 0
var ctorMaskState: Bool = true

func ctorInvTick(): Bool {
    ctorInvEvaluations += 1
    true
}

func ctorMaskAndFail(): Bool {
    ctorMaskState = false
    false
}

class ClsCtorBoom <: Exception {
    public init() {
        super("boom")
    }
}

@Contract [
    invariant [tick] ctorInvTick()
]
class ClsCtorEnsuresFail {
    var value: Int64 = 0

    @Contract [
        ensures [e] false
    ]
    init() {}
}

@Contract [
    invariant [tick] ctorInvTick()
]
class ClsCtorThrowsFail {
    var value: Int64 = 0

    @Contract [
        throws [t] ClsCtorBoom if true
    ]
    init() {}
}

@Contract [
    invariant [tick] ctorInvTick()
]
class ClsCtorRequiresFail {
    var value: Int64 = 0

    @Contract [
        requires false
    ]
    init() {}
}

// `$pre` snapshots move the exit checks into the checked branch of the generated
// entry guard; the failure must be handled the same way there.
@Contract [
    invariant [tick] ctorInvTick()
]
class ClsCtorPreEnsuresFail {
    var value: Int64 = 0

    @Contract [
        variable seen: Bool = false
        ensures $pre(seen)
    ]
    init() {
        value = 1
    }
}

@Contract [
    invariant [tick] ctorInvTick()
]
class ClsCtorUserThrow {
    var value: Int64 = 0

    init() {
        throw ClsCtorBoom()
    }
}

@Contract [
    invariant [tick] ctorInvTick()
]
class ClsCtorAssertFail {
    var value: Int64 = 0

    init() {
        @contractAssert(false)
    }
}

@Contract [
    ensures [e] false
]
func ctorNestedFailingEnsures(): Int64 {
    0
}

@Contract [
    invariant [tick] ctorInvTick()
]
class ClsCtorNestedEnsuresFail {
    var value: Int64 = 0

    init() {
        value = ctorNestedFailingEnsures()
    }
}

@Contract [
    invariant [tick] ctorInvTick() && ctorMaskState
]
class ClsCtorEnsuresMask {
    var value: Int64 = 0

    @Contract [
        ensures [e] ctorMaskAndFail()
    ]
    init() {}
}

@Test
class Test {
    @TestCase
    func testCls037CtorContractFailureInvariantOnce() {
        // `ensures` violation on the normal exit: the invariant already ran once,
        // before `ensures`; the failure must not re-run it.
        ctorInvEvaluations = 0
        var caughtEnsures = false
        try {
            let _ = ClsCtorEnsuresFail()
        } catch (e: ContractCheckEnsuresException) {
            caughtEnsures = true
        }
        @Expect(caughtEnsures, true)
        @Expect(ctorInvEvaluations, 1)

        // Same failure through the `$pre`-snapshot branch: the exit checks live inside
        // the checked branch, and the failure still must not re-run the invariant.
        ctorInvEvaluations = 0
        var caughtPreEnsures = false
        try {
            let _ = ClsCtorPreEnsuresFail()
        } catch (e: ContractCheckEnsuresException) {
            caughtPreEnsures = true
        }
        @Expect(caughtPreEnsures, true)
        @Expect(ctorInvEvaluations, 1)

        // `throws` violation on the normal exit.
        ctorInvEvaluations = 0
        var caughtThrows = false
        try {
            let _ = ClsCtorThrowsFail()
        } catch (e: ContractCheckThrowsException) {
            caughtThrows = true
        }
        @Expect(caughtThrows, true)
        @Expect(ctorInvEvaluations, 1)

        // `requires` violation happens before the body: no exit, no invariant.
        ctorInvEvaluations = 0
        var caughtRequires = false
        try {
            let _ = ClsCtorRequiresFail()
        } catch (e: ContractCheckRequiresException) {
            caughtRequires = true
        }
        @Expect(caughtRequires, true)
        @Expect(ctorInvEvaluations, 0)

        // A user exception from the body is an exceptional exit.
        ctorInvEvaluations = 0
        var caughtUser = false
        try {
            let _ = ClsCtorUserThrow()
        } catch (e: ClsCtorBoom) {
            caughtUser = true
        }
        @Expect(caughtUser, true)
        @Expect(ctorInvEvaluations, 1)

        // A `@contractAssert` failure from the body is an exceptional exit.
        ctorInvEvaluations = 0
        var caughtAssert = false
        try {
            let _ = ClsCtorAssertFail()
        } catch (e: ContractCheckAssertException) {
            caughtAssert = true
        }
        @Expect(caughtAssert, true)
        @Expect(ctorInvEvaluations, 1)

        // A nested contract violation propagating through the body is an
        // exceptional exit.
        ctorInvEvaluations = 0
        var caughtNested = false
        try {
            let _ = ClsCtorNestedEnsuresFail()
        } catch (e: ContractCheckEnsuresException) {
            caughtNested = true
        }
        @Expect(caughtNested, true)
        @Expect(ctorInvEvaluations, 1)

        // An `ensures` failure must keep its own exception type even when evaluating
        // `ensures` invalidates the invariant: the invariant is not re-run.
        ctorMaskState = true
        ctorInvEvaluations = 0
        var caughtMaskEnsures = false
        var caughtMaskInvariant = false
        try {
            let _ = ClsCtorEnsuresMask()
        } catch (e: ContractCheckEnsuresException) {
            caughtMaskEnsures = true
        } catch (e: ContractCheckInvariantException) {
            caughtMaskInvariant = true
        }
        @Expect(caughtMaskEnsures, true)
        @Expect(caughtMaskInvariant, false)
        @Expect(ctorInvEvaluations, 1)
    }
}
