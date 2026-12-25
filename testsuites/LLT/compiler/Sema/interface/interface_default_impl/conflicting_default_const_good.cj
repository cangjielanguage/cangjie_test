// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt -Woff all %f -o %output
// RUN-EXEC: %run %run_opt %output

interface I1 { const func f(): Int64 { 1 } }
interface I2 { func f(): Int64 { 2 } }
interface Requirement { const func f(): Int64 }

class C <: I1 & I2 {
    public const init() {}
    public const func f(): Int64 { 3 }
}

class WithRequirement <: I1 & I2 & Requirement {
    public const init() {}
    public const func f(): Int64 { 4 }
}

const func callF<T>(t: T): Int64 where T <: I1 { t.f() }
const result = callF<C>(C())
const other = callF<WithRequirement>(WithRequirement())

main(): Int64 { if (result == 3 && other == 4) { 0 } else { 1 } }
