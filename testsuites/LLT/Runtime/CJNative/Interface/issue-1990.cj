/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// Regression test for Cangjie/cangjie_compiler#1990.
// A class in pkgA.sub2 implements pkgA.sub1's interface through an extension
// on a generic super type in pkgB. The two packages share root package pkgA,
// so the runtime must not skip the super type search.

// EXEC: %compiler %cmp_opt %compile_lib_opt -p pkgB --output libb.%middle
// EXEC: %compiler %cmp_opt %compile_lib_opt -p pkgA_sub1 --import-path . --output liba1.%middle
// EXEC: %compiler %cmp_opt %compile_lib_opt -p pkgA_sub2 --import-path . --output liba2.%middle
// EXEC: %compiler %cmp_opt main.cj --import-path . liba1.%middle liba2.%middle libb.%middle -o %output
// RUN-EXEC: %run %run_opt %output %run_args

// SEPARATE-FILE: pkgB/b.cj
package pkgB

open public class Base<T> {}

// SEPARATE-FILE: pkgA_sub1/a1.cj
package pkgA.sub1

import pkgB.*

public interface I {
    func who(): Int64
}

extend<T> Base<T> <: I {
    public func who(): Int64 {
        42
    }
}

// SEPARATE-FILE: pkgA_sub2/a2.cj
package pkgA.sub2

import pkgB.*

public class Sub <: Base<Int64> {}

public class Plain {}

// SEPARATE-FILE: main.cj
import pkgA.sub1.*
import pkgA.sub2.*

// The static type Object keeps the interface check from being folded at compile time.
func check(o: Object): Bool {
    return o is I
}

main(): Int64 {
    let s = Sub()
    // Before the fix this returned false, then the cast aborted.
    if (!check(s)) {
        return 1
    }
    let i: I = s
    if (i.who() != 42) {
        return 2
    }
    // A class of the same root package that does not implement I.
    let p = Plain()
    if (check(p)) {
        return 3
    }
    return 0
}
