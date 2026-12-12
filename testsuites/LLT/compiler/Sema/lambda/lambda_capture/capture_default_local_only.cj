// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %compile_lib_opt %f -o %output

func h(a!: Int64 = {
    =>
        var v = 0
        func bump(): Int64 {
            v += 1
            v
        }
        bump()
}()): Int64 {
    a
}

main() {
    let f = h;
    let _ = f(2)
}
