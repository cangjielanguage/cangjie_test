// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Regression: a try-with-resources expression in an unsafe block or unsafe function is itself in
// an unsafe context and must not produce the unsafe-invocation diagnostic. The only error here is
// the unsafe 'close' override at its declaration.

// EXEC: %compiler %cmp_opt %compile_exe_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f

class U <: Resource {
    public func isClosed(): Bool {
        false
    }
    public unsafe func close(): Unit {
        println("close")
    }
}

unsafe func useInUnsafeFunc(): Unit {
    try (r = U()) {
        println("body")
    }
}

main() {
    unsafe {
        try (r = U()) {
            println("body")
        }
        useInUnsafeFunc()
    }
    0
}

/* SCAN
body
close
body
close
*/
