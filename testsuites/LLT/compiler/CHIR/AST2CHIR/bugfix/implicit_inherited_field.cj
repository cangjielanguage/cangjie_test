// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// SEPARATE-FILE: p.cj
// EXEC: %compiler %cmp_opt %compile_lib_opt p.cj -o libp.%lib_extension
package p

public open class GrandBase {
    internal var x: Int64 = 111

    public func getGrandX(): Int64 {
        x
    }
}

// SEPARATE-FILE: q.cj
// EXEC: %compiler %cmp_opt %compile_lib_opt q.cj --import-path . -o libq.%lib_extension
package q

import p.*

public open class Mid <: GrandBase {
    private var x: Int64 = 999

    public func getMidX(): Int64 {
        x
    }
}

// SEPARATE-FILE: child.cj
// EXEC: %compiler %cmp_opt -O0 child.cj --import-path . -L . -lq -lp -o %output
// EXEC-0: %run %run_opt %output %run_args
// EXEC: %compiler %cmp_opt -O2 child.cj --import-path . -L . -lq -lp -o %output
// EXEC-0: %run %run_opt %output %run_args
package p.child

import p.*
import q.*

class Sub <: Mid {
    public func read(): Int64 {
        x
    }

    public func write(value: Int64) {
        x = value
    }

    public func readThis(): Int64 {
        this.x
    }
}

main(): Int64 {
    let s = Sub()
    if (s.read() != 111 || s.readThis() != 111 || s.getMidX() != 999) {
        return 1
    }
    s.write(222)
    if (s.read() != 222 || s.readThis() != 222 || s.getGrandX() != 222 || s.getMidX() != 999) {
        return 2
    }
    return 0
}
