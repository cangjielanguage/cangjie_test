/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// DEPENDENCE: ../../pick_defination.py a
// EXEC: %compiler %cmp_opt -O2 -p a --output-type=staticlib -o liba.a
// EXEC: %compiler %cmp_opt -O2 %disableFuncInlining --dump-chir -p a/b --output-type=staticlib --import-path . -o liba.b.a
// EXEC: %python pick_defination.py liba.b_CHIR/[0-9]*_Devirtualization.chirtxt "Func @_CN3a.b1h" | compare %f --assert_flag=ASSERT_IR
// EXEC: %compiler %cmp_opt -O2 %disableFuncInlining -p a/deep/leaf --output-type=staticlib --import-path . -o liba.deep.leaf.a
// EXEC: %compiler %cmp_opt -O2 %f --import-path . -L . -la.b -la.deep.leaf -la -o %output
// EXEC: %run %output | compare %f
// EXEC: %compiler %cmp_opt -O2 %disableFuncInlining --no-sub-pkg -p a/b --output-type=staticlib --import-path . -o liba.b.a
// EXEC: %compiler %cmp_opt -O2 %disableFuncInlining --no-sub-pkg -p a/deep/leaf --output-type=staticlib --import-path . -o liba.deep.leaf.a
// EXEC: %compiler %cmp_opt -O2 %f --import-path . -L . -la.b -la.deep.leaf -la -o %output
// EXEC: %run %output | compare %f
// ASSERT_IR: scan Invoke(Class-_CN1a1XE&->@_CN1a1X1fHv
// ASSERT_IR: scan-not Apply(Class-_CN1a1XE&->@_CN1a1X1fHv
// ASSERT: scan-full direct in a.c: S.f\nvia a.b.run:  S.f\nvia a.deep.leaf.runDeep: S.f\n

package a.c

import a.*
import a.b.*
import a.deep.leaf.*

class S <: X {
    public override func f(): String { "S.f" }
}

main() {
    g = S()
    println("direct in a.c: ${g.f()}")
    println("via a.b.run:  ${run()}")
    println("via a.deep.leaf.runDeep: ${runDeep()}")
}
