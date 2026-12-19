// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// A discarded atomic load must keep its ordering role. The reader discards the
// atomic load and then reads a plain field that another thread keeps updating.
// Without the atomic load the plain read is hoisted out of the loop and only
// the initial value is ever observed.
// https://gitcode.com/Cangjie/cangjie_compiler/issues/1731

// TIMEOUT: 60
// EXEC: %compiler %cmp_opt %enableO2 %f -o %output
// EXEC-PIPE: %run %run_opt %output %run_args 2>&1 | compare %f

// ASSERT: scan reloaded

import std.sync.*
import std.time.*

class Shared {
    var value: Int64 = 0
    let a = AtomicInt64(0)
    let stop = AtomicBool(false)
}

main(): Int64 {
    let s = Shared()
    let f = spawn {
        var w: Int64 = 0
        while (!s.stop.load()) {
            w += 1
            s.value = w
        }
        return 0
    }
    sleep(20 * Duration.millisecond)
    var last: Int64 = -1
    var changes: Int64 = 0
    var i: Int64 = 0
    while (i < 5_000_000) {
        s.a.load()
        let v = s.value
        if (v != last) {
            changes += 1
            last = v
        }
        i += 1
    }
    s.stop.store(true)
    f.get()
    println(if (changes > 1) {
        "reloaded"
    } else {
        "stale"
    })
    return 0
}
