// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %enableO2 %f -o %output
// EXEC-PIPE-0: %run %run_opt %output | compare %f
// ASSERT: scan-1 2 2 1 1

interface MutAbstract { mut func f(): Int64 }
interface PlainDefault { func f(): Int64 { 2 } }
interface MutDefault { mut func f(): Int64 { 1 } }
interface PlainAbstract { func f(): Int64 }

// Both inheritance orders must reuse the only default for a class receiver.
class C <: MutAbstract & PlainDefault {}
class D <: MutDefault & PlainAbstract {}

main() {
    let c = C()
    let a: MutAbstract = c
    let b: PlainDefault = c
    let d = D()
    let x: MutDefault = d
    let y: PlainAbstract = d
    println("${a.f()} ${b.f()} ${x.f()} ${y.f()}")
}
