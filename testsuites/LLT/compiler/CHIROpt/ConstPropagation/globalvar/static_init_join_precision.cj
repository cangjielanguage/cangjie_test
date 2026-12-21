// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: ../../pick_defination.py
// EXEC: %compiler %cmp_opt %enableConstPropagation %dumpCHIRDebug -Woff unused %n.cj
// EXEC: %python pick_defination.py default_CHIR/[0-9]*_ConstantPropagation.chirtxt "Func @_CN7default6<main>Hv" | compare %f
// EXEC-PIPE-0: %run main
// ASSERT: scan Constant(0i)
// ASSERT: scan-not Load(@_CN7default5Equal5valueE)
// ASSERT: scan-not Load(@_CN7default8Straight6secondE)

var flag = true
class Equal {
    public static let value: Int64
    static init() {
        if (flag) { value = 7 } else { value = 7 }
    }
}
class Straight {
    public static let first: Int64
    public static let second: Int64
    static init() {
        first = 5
        second = first + 1
    }
}
main(): Int64 {
    if (Equal.value != 7 || Straight.second != 6) { return 1 }
    return 0
}
