// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: base.cj lib.cj helper.cj conflict.cj
// EXEC: %compiler %cmp_opt --output-type=staticlib base.cj -o libbase.a
// EXEC: %compiler %cmp_opt --output-type=staticlib --import-path . lib.cj -o libmylib.a
// EXEC: %compiler %cmp_opt --import-path . -L . -lmylib -lbase %f helper.cj -o %output
// EXEC: %run %run_opt %output %run_args
// EXEC-PIPE-1: %compiler %cmp_opt --import-path . -L . -lmylib -lbase %f conflict.cj -o %output 2>&1 | compare %f
// ASSERT: scan-1 causes ambiguous function 'f'
// ASSERT: scan-1 1 error generated
// ASSERT: scan conflict.cj:

import base.A
import mylib.{Both, Foo, I}

// Only this file's imports may contribute defaults, even when another file uses the same instance.
main(): Int64 {
    let i: I = A<Both>()
    if (i.f() == 1) { 0 } else { 1 }
}
