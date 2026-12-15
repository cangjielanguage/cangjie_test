/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f

class A<X, Y> {
    public init(a: X) {
        print("A_first")
    }
    public init(a: Y) {
        print("A_second")
    }
}

struct B<X, Y> {
    public init(a: X) {
        print("B_first")
    }
    public init(a: Y) {
        print("B_second")
    }
}

main(): Int64 {
    // After substituting X and Y, the integer literal selects Int64 in either position.
    let _ = A<Int64, Int32>(1)
    let _ = B<Int64, Int32>(1)
    let _ = A<Int32, Int64>(1)
    let _ = B<Int32, Int64>(1)
    return 0
}
// ASSERT: scan-1 A_firstB_firstA_secondB_second
