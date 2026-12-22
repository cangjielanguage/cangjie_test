// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %f %cmp_opt

enum E { Empty | Item(Int64) }

struct Other {
    Other(let x: Int64) {}
}

struct S {
    mut func run(): Unit {
        let make = { => (S(), Other(7), Empty, Item(7)) }
        func nested() {
            (S(), Other(7), E.Empty, E.Item(7))
        }
        make()
        nested()
    }
}

main() {
    var s = S()
    s.run()
}
