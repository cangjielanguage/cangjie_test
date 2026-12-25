/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC-PIPE-1: %compiler %cmp_opt %f 2>&1 | compare %f
// ASSERT: scan-2 generics type arguments do not match the constraint of 'Struct-Extern

// TC-EXT-010: the T of Extern<T> must satisfy T <: ForeignRuntime<T> --
// Extern<Int64> and a plain class without the conformance both fail
// Spec: TP 3.1 ("In Extern<T>, T must satisfy the bound ... produce type
//   errors"); s_matrix S-006.
// Intent: declaring Extern<Int64> and Extern<PlainClass> each report the
//   conformance failure. Failure signal: either accepted.
class PlainClass {
    public var v: Int64 = 0
}

main(): Int64 {
    let bad1: Extern<Int64> = PlainClass()
    let bad2: Extern<PlainClass> = PlainClass()
    0
}
