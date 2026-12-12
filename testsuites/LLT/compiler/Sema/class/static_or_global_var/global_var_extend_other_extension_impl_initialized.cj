// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Reorder the globals used by an extension member reused as an interface implementation.

// EXEC: %compiler %cmp_opt %compile_lib_opt %f -o %output

let late = 42
let early = read(A())

interface I {
    func f(): Int64
}

class A {}

extend A {
    public func f(): Int64 {
        late
    }
}

extend A <: I {}

func read(x: I): Int64 {
    x.f()
}

main() {}
