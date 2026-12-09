// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt -g -O2 %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args 2>&1 | compare default-stack.txt

func worker<T>(_: T): Unit {
    for (frame in Exception().getStackTrace()) {
        println("[frame] ${frame}")
    }
}

main(): Unit {
    let f = spawn { worker<Int64>(42) }
    f.get()
}

// (Linux) EXEC: %compiler %cmp_opt -g %stack_trace_format all %f -o %n.all
// (Linux) RUN-EXEC-PIPE: %run %run_opt %n.all %run_args 2>&1 | compare all-stack.txt

// SEPARATE-FILE: default-stack.txt
// ASSERT: scan-not Thread created by:
// ASSERT: regex \[frame\] default\.main\(\)\(.*06_get_stack_trace\.cj:17\)\s*\Z

// SEPARATE-FILE: all-stack.txt
// ASSERT: regex \[frame\].*worker<T[0-9]*>
