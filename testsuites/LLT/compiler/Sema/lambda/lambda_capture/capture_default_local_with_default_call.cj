// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Calling a function without its default argument must not make the function capture
// a local variable declared inside the default expression.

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
    let f = h
    let _ = h()
    let _ = f(2)
}
