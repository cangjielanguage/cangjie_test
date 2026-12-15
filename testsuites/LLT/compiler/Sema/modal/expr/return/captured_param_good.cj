// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %local %cmp_opt %f -Woff all -o %output
// RUN-EXEC: %run %run_opt %output %run_args

class Cell {
    let value: Int64
    init(value: Int64) { this.value = value }
    exclave init(this @local!, value: Int64) { this.value = value }
}

class Holder {
    let cell: Cell
    init(cell: Cell) { this.cell = cell }
    exclave init(this @local!, cell: Cell @local!) { this.cell = cell }
}

func check(cell: Cell @local?, holder: Holder @local?): Int64 {
    @local? func explicit(): Cell @local? { exclave { return cell } }
    @local? func implicit(): Cell @local? { exclave { cell } }
    @local? func field(): Cell @local? { exclave { holder.cell } }
    @local? func nested(): Cell @local? {
        exclave {
            @local? func inner(): Cell @local? { exclave { return holder.cell } }
            inner()
        }
    }
    let lambda: (() -> Cell @local?) @local? = { => exclave { cell } }
    explicit().value + implicit().value + field().value + nested().value + lambda().value
}

main(): Int64 {
    let cell = Cell(7)
    let local: Cell @local! = Cell(7)
    let holder: Holder @local! = Holder(local)
    if (check(cell, Holder(cell)) == 35 && check(local, holder) == 35) { 0 } else { 1 }
}
