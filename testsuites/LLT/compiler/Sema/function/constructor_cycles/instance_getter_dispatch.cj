// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %output | compare %f
// ASSERT: scan 7

open class B {
    public open prop next: Int64 { get() { C().x } }
}
class D <: B {
    public override prop next: Int64 { get() { 7 } }
}
class C {
    let x: Int64
    init() { let b: B = D(); x = b.next }
}
main() { println(C().x) }
