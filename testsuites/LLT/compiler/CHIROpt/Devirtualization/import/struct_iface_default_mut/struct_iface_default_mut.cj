// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: ../../../pick_defination.py pkg.cj
//
// Regression: the interface default mut method must preserve its receiver
// storage and write it back on both normal and exceptional exits. The wrapper
// catches and rethrows failures around the raw method call. Its unboxing reads
// the updated value from the box, and the final executable checks the field update.
//
// EXEC: %compiler %cmp_opt %enableO2 %enableDevirtualization %dumpCHIRDebug %compile_lib_opt -Woff all pkg.cj -o test0.%middle
// EXEC: %python pick_defination.py test0_CHIR/[0-9]*_Devirtualization.chirtxt "Func @_CMN3pkg1I4foo2Hv$N3pkg1SE$CN3pkg1IE" | compare %f
// EXEC: %compiler %cmp_opt -Woff all test0.%middle %n.cj
// RUN-EXEC-PIPE-0: %run main
// ASSERT: scan-2 UnBoxToValue
// ASSERT: scan TryApply(Struct-_CN3pkg1SE->@_CN3pkg1I4foo2Hv
// ASSERT: scan-2 StoreElementRef
// ASSERT: scan GetException
// ASSERT: scan RaiseException
// ASSERT: scan-not ClassStaticCast

import pkg.*

main() {
    var s: S = S()
    let r = s.foo2()
    if (r == 1 && s.x == 1) {
        return 0
    }
    return 1
}
