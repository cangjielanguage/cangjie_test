// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: %n.old.cj %n.new.cj
// EXEC: %cpfile %n.old.cj %n.types.cj
// EXEC: %compiler %incrementalCompile %cmp_opt %n.types.cj %f -o %output
// EXEC: %cpfile %n.new.cj %n.types.cj
// EXEC-PIPE-1: %compiler %incrementalCompile %cmp_opt --diagnostic-format=noColor %n.types.cj %f -o %output 2>&1 | compare %f

func check(b: Base): Int64 {
    match (b) {
        case _: A => 1
    }
}

main() { println(check(A())) }

// ASSERT: scan error: non-exhaustive patterns
