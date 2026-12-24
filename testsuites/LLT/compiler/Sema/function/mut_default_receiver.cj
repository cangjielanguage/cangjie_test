// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %output | compare %f

struct S {
    var v: Int64 = 1
    mut func m(x!: Int64 = v, y!: Int64 = this.v): Int64 {
        v += 1
        x + y
    }
}

main() {
    var s = S()
    println(s.m())
    println(s.m())
}

// ASSERT: scan 2
// ASSERT: scan 4
