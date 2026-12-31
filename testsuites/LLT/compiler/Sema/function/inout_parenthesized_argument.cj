// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %cmp_opt %noColor %f -o %output 2>&1 | compare %f
// ASSERT: scan-3 'inout' can only qualify variable defined with 'var'
// ASSERT: scan cannot use mutable function on immutable value

foreign func f(p: CPointer<Int64>): Int32

struct S {
    mut func h() {
        var x: Int64 = 0
        unsafe {
            f(inout (x))
            f(inout ((x)))
            f(inout 1)
        }
    }
}

main() {
    let s = S()
    s.h()
}
