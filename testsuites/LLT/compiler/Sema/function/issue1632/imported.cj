// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: pkga.cj
// EXEC: %compiler %cmp_opt --output-type=staticlib -o libpkga.a pkga.cj
// EXEC-PIPE-1: %compiler %cmp_opt --import-path . -L . -lpkga %f -o %output 2>&1 | compare %f
// ASSERT: scan-5 error: the variable qualified by 'inout' cannot be directly or indirectly derived from an instance of a 'class'

import pkga.*
class Holder { var s = S() }
main() {
    let h = Holder()
    h.s.nonFrozenInout()
    h.s.frozenInout()
    h.s.explicitField()
    h.s.p = 5
    h.s.indirect = 5
}
