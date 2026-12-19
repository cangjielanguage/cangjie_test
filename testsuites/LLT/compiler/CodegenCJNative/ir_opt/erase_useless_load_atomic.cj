// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// A discarded atomic load must keep its ordering role. The writer publishes
// `data` and then stores to the atomic; the reader discards the atomic load and
// then reads `data` in a bounded loop. Without the atomic load the plain read
// is hoisted out of the loop and the published value is never observed, so the
// loop runs to its bound and prints "not seen".
// https://gitcode.com/Cangjie/cangjie_compiler/issues/1731

// TIMEOUT: 30
// EXEC: %compiler %cmp_opt %enableO2 %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args 2>&1 | compare %f

// ASSERT: scan saw 42

import std.sync.*

class Box {
    var data: Int64 = 0
    let a: AtomicInt64 = AtomicInt64(0)
    let started: AtomicInt64 = AtomicInt64(0)
}

let box = Box()

main() {
    let writer = spawn {
        while (box.started.load() == 0) {}
        box.data = 42
        box.a.store(1)
    }
    box.started.store(1)
    var v: Int64 = 0
    for (_ in 0..50_000_000) {
        box.a.load()
        v = box.data
        if (v != 0) {
            break
        }
    }
    writer.get()
    println(if (v != 0) {
        "saw ${v}"
    } else {
        "not seen"
    })
}
