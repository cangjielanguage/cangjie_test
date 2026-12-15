// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Regression: taking 'inout' of a member of a stack-allocated struct variable remains legal after
// the generic class-like receiver checks were tightened.

// EXEC: %compiler %cmp_opt %compile_exe_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f

struct S {
    public var n: Int64 = 5
}

main() {
    var s = S()
    let cf: CFunc<(CPointer<Int64>) -> Unit> = { p => unsafe { p.write(77) } }
    unsafe { cf(inout s.n) }
    println(s.n)
    0
}

/* SCAN
77
*/
