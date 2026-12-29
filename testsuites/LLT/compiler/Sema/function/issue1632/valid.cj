// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: pkga.cj
// EXEC: %compiler %cmp_opt --output-type=staticlib -o libpkga.a pkga.cj
// EXEC: %compiler %cmp_opt --import-path . -L . -lpkga %f -o %output
// EXEC: %run %run_opt %output %run_args

import pkga.*
class Holder { var s = S() }
main() {
    let h = Holder()
    if (h.s.p != 1) { return 1 }
    h.s.localOnly()
    var s = S()
    s.nonFrozenInout()
    s.p = 5
    s.indirect = 5
    if (s.x == 77 && h.s.x == 77) { 0 } else { 2 }
}
