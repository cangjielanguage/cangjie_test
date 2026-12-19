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
    mut func echo(value: T): T { value }
}

struct IntFirst <: I<Int32> & I<String> {}
struct StringFirst <: I<String> & I<Int32> {}

interface Inherited<T> <: I<T> {}
struct ThroughParents <: Inherited<String> & Inherited<Int32> {}

interface Declared<T> {
    mut func echo(value: T): T
}
struct Sibling <: Declared<String> & I<Int32> & Declared<Int32> & I<String> {}

main(): Int64 {
    var intFirst = IntFirst()
    var stringFirst = StringFirst()
    let number: Int32 = -1234567
    let text = "String and Int32 must use different interface instances"
    if (intFirst.echo(number) != number) { return 1 }
    if (intFirst.echo(text) != text) { return 2 }
    if (stringFirst.echo(number) != number) { return 3 }
    if (stringFirst.echo(text) != text) { return 4 }
    var throughParents = ThroughParents()
    if (throughParents.echo(number) != number) { return 5 }
    if (throughParents.echo(text) != text) { return 6 }
    var sibling = Sibling()
    if (sibling.echo(number) != number) { return 7 }
    if (sibling.echo(text) != text) { return 8 }
    return 0
}
