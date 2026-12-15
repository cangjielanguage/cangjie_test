// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Regression: instance fields may be accessed directly in a finalizer body; only capturing
// fields in a nested function or lambda is forbidden. This mirrors std.fs File's finalizer.

// EXEC: %compiler %cmp_opt %compile_exe_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f

class C {
    var x: Int64 = 1
    var flag: Bool = false

    ~init() {
        if (x > 0) {
            x = 2
            flag = true
        }
    }
}

main() {
    let _ = C()
    println("ok")
    0
}

/* SCAN
ok
*/
