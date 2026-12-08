/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// CT-INH-055: an extend member that replays its contract with a member-level
// `inherits requires` must have the inherited clause renamed to the member's
// parameter names by position, exactly like a class implementor. The enclosing
// extend carries a type-level `@Contract` so the member contract is lowered by
// the extend generator (`processExtendMethod`), not the standalone member path.
// EXEC: %compiler %import-cangjie-stdx %cmp_opt -o %n.%suffix %f %cmp_utest_opt
// RUN-EXEC: %set_stdx_path %run %run_opt %n.%suffix %run_utest_opt %run_args
import stdx.contract.macros.*

@Contract
interface InhExtMemberIface {
    @Contract [
        requires [r1] n > 0
    ]
    func take(n: Int64): Int64
}

class InhExtMemberHost {
    public init() {}
}

@Contract []
extend InhExtMemberHost <: InhExtMemberIface {
    // Renamed from `n` to `x`: the inherited clause must bind by position.
    @Contract [
        inherits requires InhExtMemberIface.r1
    ]
    public func take(x: Int64): Int64 {
        x
    }
}

@Test
class Test {
    @TestCase
    func testExtendMemberInheritedRequiresRename() {
        let host = InhExtMemberHost()
        var caught = false
        try {
            host.take(-1)
        } catch (e: ContractCheckRequiresException) {
            caught = true
        }
        @Expect(caught, true)
        @Expect(host.take(5), 5)
    }
}
