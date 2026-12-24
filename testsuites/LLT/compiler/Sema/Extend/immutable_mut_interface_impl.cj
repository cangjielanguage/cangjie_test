// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output %run_args

interface I {
    mut func f(): Int64
}

interface Child <: I {}

interface Other {
    mut func g(): Int64
}

extend String <: I {
    public mut func f(): Int64 { this.size }
    public mut func g(): Int64 { 9 }
}

extend String <: Other {}

extend<T> Range<T> <: Child {
    public mut func f(): Int64 { 7 }
}

main(): Int64 {
    var s = "abc"
    var r = 1..4
    if (s.f() != 3 || s.g() != 9 || r.f() != 7) {
        return 1
    }
    0
}
