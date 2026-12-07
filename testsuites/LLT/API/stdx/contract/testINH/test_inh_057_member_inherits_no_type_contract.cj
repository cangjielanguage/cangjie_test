/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// CT-INH-057: a member-level `inherits` does not require the enclosing
// type to carry a type-level `@Contract`. The member macro resolves the target
// metadata directly and expands the inherited clauses in place.
// EXEC: %compiler %import-cangjie-stdx %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %set_stdx_path %run %run_opt %n.%suffix %run_utest_opt %run_args
import stdx.contract.macros.*

const LIMIT: Int64 = 100

class MyExc <: Exception {
    init() {
        super("MyExc")
    }
}

@Contract [
    invariant true
]
interface InhNoTypeIface {
    @Contract [
        requires [r1] n > 0
        ensures [e1] r: r < LIMIT
        throws [t1] MyExc if n > LIMIT
        variable checks: Int64 = 0
    ]
    func deposit(n: Int64): Int64
}

// No type-level `@Contract`: only the member declares `inherits`.
class InhNoTypeWallet <: InhNoTypeIface {
    public var bal: Int64 = 0

    public init() {}

    @Contract [
        inherits requires InhNoTypeIface.r1
        inherits ensures InhNoTypeIface.e1
        inherits throws InhNoTypeIface.t1
        inherits variable InhNoTypeIface.checks
        requires [own] checks >= 0
    ]
    public func deposit(amount: Int64): Int64 {
        bal += amount
        bal
    }
}

class InhNoTypeRenamed <: InhNoTypeIface {
    public var bal: Int64 = 0

    public init() {}

    @Contract [
        inherits ensures e2 = InhNoTypeIface.e1
    ]
    public func deposit(amount: Int64): Int64 {
        bal += amount
        bal
    }
}

@Test
class TestInh057 {
    @TestCase
    func inheritedRequiresWithoutTypeContract() {
        var caught = false
        try {
            InhNoTypeWallet().deposit(0)
        } catch (e: ContractCheckRequiresException) {
            caught = true
        }
        @Expect(caught, true)
    }

    @TestCase
    func inheritedEnsuresWithoutTypeContract() {
        let wallet = InhNoTypeWallet()
        wallet.bal = LIMIT
        var caught = false
        try {
            wallet.deposit(1)
        } catch (e: ContractCheckEnsuresException) {
            caught = true
        }
        @Expect(caught, true)
    }

    @TestCase
    func inheritedThrowsWithoutTypeContract() {
        var caught = false
        try {
            InhNoTypeWallet().deposit(LIMIT + 1)
        } catch (e: ContractCheckThrowsException) {
            caught = true
        }
        @Expect(caught, true)
    }

    @TestCase
    func inheritedVariableWithoutTypeContract() {
        @Expect(InhNoTypeWallet().deposit(1), 1)
    }

    @TestCase
    func renamedEnsuresWithoutTypeContract() {
        let wallet = InhNoTypeRenamed()
        wallet.bal = LIMIT
        var caught = false
        try {
            wallet.deposit(1)
        } catch (e: ContractCheckEnsuresException) {
            caught = true
        }
        @Expect(caught, true)
    }
}
