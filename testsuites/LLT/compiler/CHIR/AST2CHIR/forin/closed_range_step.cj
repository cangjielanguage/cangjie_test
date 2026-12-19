// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args 2>&1 | compare %f
// ASSERT: scan ascending=012345 descending=543210 nested=012 default=012 stride=024 open=012 done

// Issue #1830: use the same unit-step test before and after range desugaring.
main() {
    print("ascending=")
    for (i in 0..=5:(1)) {
        print(i)
    }
    print(" descending=")
    for (i in 5..=0:(-1)) {
        print(i)
    }
    print(" nested=")
    for (i in 0..=2:((1))) {
        print(i)
    }
    print(" default=")
    for (i in 0..=2) {
        print(i)
    }
    print(" stride=")
    for (i in 0..=5:(2)) {
        print(i)
    }
    print(" open=")
    for (i in 0..3:(1)) {
        print(i)
    }
    println(" done")
}
