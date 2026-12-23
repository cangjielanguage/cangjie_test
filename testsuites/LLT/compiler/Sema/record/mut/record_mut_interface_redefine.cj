// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %n.cj -o %output 2>&1 |compare %f

// A sub-interface cannot redefine an inherited function with a different `mut` modifier.
interface I1 {
    func f(): Unit
}

interface I2 <: I1 {
    mut func f(): Unit
}

interface J1 {
    mut func g(): Unit
}

interface J2 <: J1 {
    mut func g(): Unit
}

main() {}

// ASSERT: scan 'mut' modifier of 'f' is incompatible with that in interface 'I1'
// ASSERT: scan-not 'g'
// ASSERT: scan 1 error generated
