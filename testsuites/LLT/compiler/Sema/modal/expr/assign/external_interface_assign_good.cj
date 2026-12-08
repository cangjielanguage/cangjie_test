// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %local %f -Woff all -o %output
// RUN-EXEC: %run %run_opt %output | compare %f
// ASSERT: scan-begin 2
// ASSERT: scan-next 1
// ASSERT: scan-next 3
// ASSERT: scan-next 4

interface I {
    func code(this @ local?): Int64
}

class Ref <: I {
    let n: Int64
    exclave init(this @ local!, n: Int64) { this.n = n }
    public func code(this @ local?): Int64 { n }
}

struct Entry <: I {
    let number: Int64
    exclave init(this @ local!, number: Int64) { this.number = number }
    public func code(this @ local?): Int64 { number }
}

class Holder {
    var item: I
    var items: VArray<Entry, $1>

    exclave init(this @ local!, value: I @ local!) {
        item = value
        items = [Entry(0)]
    }

    func setItem(this @ local!, value: I @ local!) {
        item = value
    }
}

func update(holder: Holder @ local!, value: I @ local!, entry: Entry @ local!) {
    holder.item = value
    holder.items[0] = entry
}

main() {
    let first: I @ local! = Ref(1) @ local!
    let next: I @ local! = Ref(2) @ local!
    let holder: Holder @ local! = Holder(first)
    holder.setItem(next)
    println(holder.item.code())
    let entry: Entry @ local! = Entry(3)
    update(holder, first, entry)
    println(holder.item.code())
    println(holder.items[0].number)
    let local: I @ local! = Entry(4) @ local!
    println(local.code())
}
