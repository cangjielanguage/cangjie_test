// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// (not Windows) RUN-EXEC: %run env cjEnableGC=2 cjHeapSize=96MB %run_opt %output %run_args
// (Windows) RUN-EXEC: set "cjEnableGC=2" && set "cjHeapSize=96MB" && %run %run_opt %output %run_args

import std.ref.*
import std.runtime.*
import std.sync.*

class BarrierValue {
    let id: Int64

    init(id: Int64) {
        this.id = id
    }
}

struct BarrierPair {
    let first: BarrierValue
    let second: BarrierValue

    init(first: BarrierValue, second: BarrierValue) {
        this.first = first
        this.second = second
    }
}

class BarrierOwner {
    var pair: BarrierPair
    let array: Array<BarrierPair>
    let atomic: AtomicReference<BarrierValue>

    init(value: BarrierValue) {
        this.pair = BarrierPair(value, value)
        this.array = Array<BarrierPair>(4, repeat: pair)
        this.atomic = AtomicReference<BarrierValue>(value)
    }
}

func updateReferences(owner: BarrierOwner, kept: BarrierValue, live: AtomicBool, ready: AtomicBool): Unit {
    let weak = WeakRef<BarrierValue>(kept, CleanupPolicy.EAGER)
    let cleared = WeakRef<BarrierValue>(kept, CleanupPolicy.DEFERRED)
    cleared.clear()
    var id: Int64 = 0
    ready.store(true)
    while (live.load()) {
        let first = BarrierValue(id)
        let second = BarrierValue(id + 1)
        owner.atomic.store(first)
        if (owner.atomic.swap(second).id != id || owner.atomic.compareAndSwap(first, kept) ||
            !owner.atomic.compareAndSwap(second, kept) || owner.atomic.load().id != kept.id) {
            throw Exception("atomic reference update failed during collection")
        }

        owner.pair = BarrierPair(first, second)
        let batch = [owner.pair, BarrierPair(second, first)]
        batch.copyTo(owner.array, 0, 1, batch.size)
        if (owner.array[1].first.id != id || owner.array[2].second.id != id ||
            weak.value.getOrThrow().id != kept.id || cleared.value.isSome()) {
            throw Exception("collection changed a copied reference or weak reference")
        }
        id += 2
    }
}

main(): Unit {
    let kept = BarrierValue(-1)
    let graph = Array<BarrierOwner>(4096, {_ => BarrierOwner(kept)})
    let live = AtomicBool(true)
    let started = [AtomicBool(false), AtomicBool(false)]
    let workers = Array<Future<Unit>>(started.size, {index =>
        spawn { => updateReferences(graph[index], kept, live, started[index]) }
    })

    try {
        while (!started.all({flag => flag.load()})) {
            sleep(Duration.millisecond)
        }
        let start = getGCCount()
        // Requests can coalesce. Keep the workers running until collections complete.
        for (_ in 0..400) {
            if (getGCCount() >= start + 6) {
                break
            }
            gc(heavy: true)
            sleep(5 * Duration.millisecond)
        }
        if (getGCCount() < start + 6) {
            throw Exception("concurrent workload did not complete enough collections")
        }
    } finally {
        live.store(false)
    }
    for (worker in workers) {
        worker.get()
    }
    for (index in started.size..graph.size) {
        if (graph[index].pair.second.id != kept.id) {
            throw Exception("collection changed a retained object")
        }
    }
}
