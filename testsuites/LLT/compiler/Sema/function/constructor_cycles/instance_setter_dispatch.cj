// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %output | compare %f
// ASSERT: scan 7

open class Base {
    public open mut prop value: Int64 {
        get() { 0 }
        set(v) { let _ = C() }
    }
}

class Derived <: Base {
    var stored = 0
    public override mut prop value: Int64 {
        get() { stored }
        set(v) { stored = v }
    }
}

class C {
    let target: Base = Derived()
    init() { target.value = 7 }
}

main() { println(C().target.value) }
