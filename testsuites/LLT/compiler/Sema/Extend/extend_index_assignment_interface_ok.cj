// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// EXEC: %run %run_opt %output

interface IGet {
    operator func [](index: Bool): Int64 { 1 }
}

interface ISet {
    func elements(): Array<Int64>
    operator func [](index: Int64, value!: Int64): Unit {
        elements()[index] = value
    }
}

interface IInherited <: ISet {}

extend Int64 <: IGet {}

extend String <: IGet {}

enum E {
    A(Array<Int64>)
}

extend E <: ISet {
    public func elements(): Array<Int64> {
        match (this) {
            case A(arr) => arr
        }
    }
}

enum F {
    B(Array<Int64>)
}

extend F <: IInherited {
    public func elements(): Array<Int64> {
        match (this) {
            case B(arr) => arr
        }
    }
}

main(): Int64 {
    let e = E.A([1, 2, 3])
    e[0] = 4
    if (e.elements()[0] != 4) {
        return 1
    }
    let f = F.B([1, 2, 3])
    f[1] = 5
    if (f.elements()[1] != 5) {
        return 2
    }
    let n = 1
    let s = "abc"
    return n[true] + s[false] - 2
}
