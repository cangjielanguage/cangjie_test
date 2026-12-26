// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: lib.cj other.cj
// EXEC: %compiler %cmp_opt --output-type=staticlib lib.cj -o libmylib.a
// EXEC-PIPE-1: %compiler %cmp_opt --import-path . -L . -lmylib %f other.cj -o %output 2>&1 | compare %f
// EXEC-PIPE-1: %compiler %cmp_opt --import-path . -L . -lmylib other.cj %f -o %output 2>&1 | compare %f
// ASSERT: scan-1 causes ambiguous function 'f'
// ASSERT: scan-1 1 error generated
// ASSERT: scan other.cj:

import mylib.{A, Both, Foo, I}
class Holder<T> { let a = A<T>() }

// Checking Holder<Both> here must not hide the nested A<Both> conflict in other.cj.
main() {
    let h = Holder<Both>()
    let i: I = h.a
    println(i.f())
    other()
}
