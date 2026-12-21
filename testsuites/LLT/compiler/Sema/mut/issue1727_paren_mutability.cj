// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %frontendCompiler %typecheck %noColor %f 2>&1 | compare %f
// ASSERT: scan-2 cannot be modified in immutable function
// ASSERT: scan-1 cannot access mutable function

struct Inner {
    public var x: Int64 = 1
    public mut func inc(): Unit { x += 1 }
}

struct OuterA {
    public var inner: Inner = Inner()
    public func bad(): Unit {
        (inner).inc()
    }
}

struct OuterB {
    public var n: Int64 = 10
    public mut func badMut(): Unit { n += 1 }
    public func bad(): Unit {
        (this).badMut()
    }
}

struct S {
    public var x: Int64 = 1
    public mut prop p: Int64 {
        get() { x }
        set(v) { x = v }
    }
}

struct OuterC {
    public var s: S = S()
    public func bad(): Unit {
        (s).p++
    }
}

main(): Unit {}
