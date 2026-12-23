// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// ERRCHECK: %compiler %cmp_opt %compile_lib_opt %f -o %output

let g1 = read(C())
let g2: Int64 = source()

func source(): Int64 {
    42
}

interface I {
    prop value: Int64
}

interface J {
    prop value: Int64 {
        get() {
            g2
        }
    }
}

class C <: I & J {}

func read(x: I): Int64 {
    x.value
}

main() {
    println(g1)
}

// ASSERT: scan-1 error: global/static variable 'g2' is used before initialization during initializing 'g1'
// ASSERT: scan-1 1 error generated
