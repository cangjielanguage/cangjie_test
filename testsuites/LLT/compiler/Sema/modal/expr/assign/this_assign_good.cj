// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %local %f -Woff all -o %output
// RUN-EXEC: %run %run_opt %output

interface I {
    func code(this @local?): Int64
}

class C <: I {
    var item: I
    let n: Int64

    exclave init(this @local!, item: I @local!, n: Int64) {
        this.item = item
        this.n = n
    }

    func setImplicit(this @local!) {
        item = this
    }

    func setExplicit(this @local!) {
        this.item = this
    }

    exclave func readAsInterface(this @local!): Int64 {
        let alias: I @local! = this
        alias.code()
    }

    public func code(this @local?): Int64 { n }
}

class Seed <: I {
    exclave init(this @local!) {}
    public func code(this @local?): Int64 { 0 }
}

main(): Int64 {
    let first: C @local! = C(Seed(), 1)
    let second: C @local! = C(Seed(), 2)
    first.setImplicit()
    second.setExplicit()
    if (first.item.code() != 1 || second.item.code() != 2 || second.readAsInterface() != 2) {
        return 1
    }
    0
}
