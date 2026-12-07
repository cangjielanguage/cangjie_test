// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// (not Windows) RUN-EXEC: %run env cjEnableGC=2 cjHeapSize=64MB %run_opt %output %run_args
// (Windows) RUN-EXEC: set "cjEnableGC=2" && set "cjHeapSize=64MB" && %run %run_opt %output %run_args

import std.ref.*
import std.runtime.*
import std.sync.*

let finalized = AtomicInt64(0)

class LargeValue {
    let bytes: Array<UInt8>

    init(size: Int64) {
        this.bytes = Array<UInt8>(size, repeat: 17)
    }
}

class FinalizableValue {
    let payload: LargeValue

    init(size: Int64) {
        this.payload = LargeValue(size)
    }

    ~init() {
        finalized.fetchAdd(1)
    }
}

func createGarbage(policy: CleanupPolicy): WeakRef<LargeValue> {
    let value = FinalizableValue(64 * 1024)
    return WeakRef<LargeValue>(value.payload, policy)
}

main(): Unit {
    let survivor = FinalizableValue(128 * 1024)
    let live = WeakRef<LargeValue>(survivor.payload, CleanupPolicy.EAGER)
    let dead = Array<WeakRef<LargeValue>>(32, {index =>
        createGarbage(if (index % 2 == 0) { CleanupPolicy.EAGER } else { CleanupPolicy.DEFERRED })
    })
    let pinned = Array<UInt8>(4096, repeat: 29)
    let handle = unsafe { acquireArrayRawData(pinned) }
    try {
        for (_ in 0..100) {
            gc(heavy: true)
            if (finalized.load() >= dead.size && dead.all({ref => ref.value.isNone()})) {
                break
            }
            sleep(2 * Duration.millisecond)
        }
        if (finalized.load() != dead.size || !dead.all({ref => ref.value.isNone()})) {
            throw Exception("mixed collection left weak references or finalizers pending")
        }
        if (live.value.getOrThrow().bytes[survivor.payload.bytes.size - 1] != 17) {
            throw Exception("mixed collection lost a reachable large array")
        }
        unsafe { handle.pointer.write(31) }
        if (pinned[0] != 31 || pinned[pinned.size - 1] != 29) {
            throw Exception("mixed collection did not preserve pinned array storage")
        }
    } finally {
        unsafe { releaseArrayRawData(handle) }
    }
}
