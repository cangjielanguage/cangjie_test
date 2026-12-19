// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// RUN-EXEC: %run %output
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// RUN-EXEC: %run %output

import std.runtime.*
import std.sync.*

let failedFinalizers = AtomicInt64(0)
let completedFinalizers = AtomicInt64(0)
class D {
    let failed: Bool
    init(failed: Bool) { this.failed = failed }
    init() {
        this(true)
        throw Exception("outer construction failed")
    }
    init(value: Int64) {
        this()
    }
    ~init() {
        if (failed) { failedFinalizers.fetchAdd(1) }
        else { completedFinalizers.fetchAdd(1) }
    }
}
func createObjects() {
    for (i in 0..1000) {
        try { D() } catch (_: Exception) {}
        try { D(1) } catch (_: Exception) {}
        D(false)
    }
}
main(): Int64 {
    createObjects()
    for (i in 0..10) {
        GC(heavy: true)
        sleep(Duration.millisecond * 20)
    }
    if (failedFinalizers.load() != 0 || completedFinalizers.load() == 0) { return 1 }
    return 0
}
