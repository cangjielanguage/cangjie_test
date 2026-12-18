// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %n.cj -o %output 2>&1 |compare %f

// A compound assignment to a property calls its getter. The access level error below stops
// the pipeline after Sema, so the desugared AST is not checked and these diagnostics guard
// the pre-desugar getter collection.
class Box {
    public var v: Int64 = 42
}

let g1 = compound()
let g3 = increase()
let g2 = Box()
let g4 = Box()

class Helper {
    public mut prop p: Int64 {
        get() {
            g2.v
        }
        set(_) {}
    }
    public mut prop q: Int64 {
        get() {
            g4.v
        }
        set(_) {}
    }
}

func compound(): Int64 {
    let h = Helper()
    h.p += 1
    return 1
}

func increase(): Int64 {
    let h = Helper()
    h.q++
    return 1
}

private class Hidden {}

public func leak(): Hidden {
    Hidden()
}

main() {}

// ASSERT: scan global/static variable 'g2' is used before initialization during initializing 'g1'
// ASSERT: scan global/static variable 'g4' is used before initialization during initializing 'g3'
// ASSERT: scan 'public' declaration uses 'private' types
// ASSERT: scan 3 errors generated
