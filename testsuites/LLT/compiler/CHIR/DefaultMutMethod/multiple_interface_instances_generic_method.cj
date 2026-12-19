// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Regression for #1819: default mut wrappers must preserve each interface instance.
// EXEC: %compiler %cmp_opt -O0 -Woff unused %f -o %output
// EXEC-PIPE-0: %run %output
// EXEC: %compiler %cmp_opt %enableO2 -Woff unused %f -o %output
// EXEC-PIPE-0: %run %output

interface I<T> {
    mut func echo<U>(value: T, tag: U): T { value }
}

struct IntFirst <: I<Int32> & I<String> {}
struct StringFirst <: I<String> & I<Int32> {}

main(): Int64 {
    var intFirst = IntFirst()
    var stringFirst = StringFirst()
    let number: Int32 = -1234567
    let text = "String and Int32 must use different interface instances"
    if (intFirst.echo<Bool>(number, true) != number) { return 1 }
    if (intFirst.echo<Bool>(text, true) != text) { return 2 }
    if (stringFirst.echo<Bool>(number, false) != number) { return 3 }
    if (stringFirst.echo<Bool>(text, false) != text) { return 4 }
    return 0
}
