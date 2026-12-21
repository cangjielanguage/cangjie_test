// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: frozen_reflection_lib.cj.d ../pick_defination.py
// EXEC: cp frozen_reflection_lib.cj.d reflpkg.cj
// EXEC: %compiler %cmp_opt -O2 --output-type=staticlib reflpkg.cj -o reflpkg.%middle
// EXEC: %compiler %cmp_opt -O2 %disableFuncInlining %enableDevirtualization %dumpCHIRDebug reflpkg.%middle %f
// RUN-EXEC: %run main
// EXEC: %python pick_defination.py reflclient_CHIR/[0-9]*_Devirtualization.chirtxt "Func @_CN7reflpkg1CIG_E3getHv" | compare %f --assert_flag=ASSERT_ORIGINAL
// EXEC: %python pick_defination.py reflclient_CHIR/[0-9]*_Devirtualization.chirtxt "Func @_CIN7reflpkg1CIG_E3getHv" | compare %f --assert_flag=ASSERT_FROZEN
// ASSERT_ORIGINAL: scan [imported]
// ASSERT_ORIGINAL: scan declaredParent:
// ASSERT_FROZEN: scan [generic_instantiated]
// ASSERT_FROZEN: scan [noReflectInfo]
// ASSERT_FROZEN: scan-not [imported]
// ASSERT_FROZEN: scan-not declaredParent:

package reflclient

import reflpkg.*
import std.reflect.*

public func runImported(): Int64 {
    let cls: I<Int64> = C<Int64>(11)
    let st: I<Int64> = S<Int64>(7)
    let def: Default<Int64> = D<Int64>()
    cls.get() + cls.echo<Int64>(3) + st.get() + st.echo<Int64>(8) + def.defaultValue(9)
}

main(): Int64 {
    if (runImported() != 38) {
        return 1
    }
    let pkg = PackageInfo.get("reflclient")
    for (name in ["get", "echo", "defaultValue"]) {
        if (!pkg.getFunctions(name).isEmpty()) {
            return 2
        }
    }
    if (pkg.getFunctions("runImported").size != 1) {
        return 3
    }
    let cls = C<Int64>(13)
    let clsMethod = TypeInfo.of<C<Int64>>().getInstanceFunction("get", [])
    if ((clsMethod.apply(cls) as Int64) != Some(13)) {
        return 4
    }
    let st = S<Int64>(17)
    let stMethod = TypeInfo.of<S<Int64>>().getInstanceFunction("get", [])
    if ((stMethod.apply(st) as Int64) != Some(17)) {
        return 5
    }
    return 0
}
