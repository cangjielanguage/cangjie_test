// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// A discarded atomic load must keep its ordering role. The writer publishes
// `data` and then stores to the atomic; the reader discards the atomic load and
// then reads `data`. Without the atomic load the reader never observes the
// published value and spins forever.
// https://gitcode.com/Cangjie/cangjie_compiler/issues/1731

// TIMEOUT: 60
// EXEC: %compiler %cmp_opt %enableO2 %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args 2>&1 | compare %f

// ASSERT: scan saw 42

import std.sync.*
import std.time.*

class Box {
    var data: Int64 = 0
    let a: AtomicInt64 = AtomicInt64(0)
}

let box = Box()

main() {
    let writer = spawn {
        sleep(Duration.millisecond * 20)
        box.data = 42
        box.a.store(1)
    }
    while (true) {
        box.a.load()
        let v = box.data
        if (v != 0) {
            println("saw ${v}")
            break
        }
    }
    writer.get()
}
