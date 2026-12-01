// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// (not Windows) RUN-EXEC: %run env cjEnableGC=2 cjHeapSize=128MB cjGCThreshold=2MB %run_opt %output %run_args
// (Windows) RUN-EXEC: set "cjEnableGC=2" && set "cjHeapSize=128MB" && set "cjGCThreshold=2MB" && %run %run_opt %output %run_args

import std.runtime.*

class RememberedValue {
    let id: Int64
    let bytes: Array<UInt8>

    init(id: Int64) {
        this.id = id
        this.bytes = Array<UInt8>(256, repeat: UInt8(id))
    }
}

struct RememberedPair {
    let first: ?RememberedValue
    let second: ?RememberedValue

    init(first: ?RememberedValue, second: ?RememberedValue) {
        this.first = first
        this.second = second
    }
}

class RememberedOwner {
    var field: ?RememberedValue = None
    var pair = RememberedPair(None, None)
    let slots = Array<?RememberedValue>(4, repeat: None)
    let pairs = Array<RememberedPair>(3, repeat: RememberedPair(None, None))
}

func allocateYoungBatch(): Unit {
    let batch = Array<Array<UInt8>>(128, {_ => Array<UInt8>(8192, repeat: 7)})
    blackBox(batch)
}

func collectUnderPressure(): Unit {
    let start = getGCCount()
    for (_ in 0..64) {
        allocateYoungBatch()
        sleep(Duration.millisecond)
        if (getGCCount() > start) {
            return
        }
    }
    throw Exception("allocation did not complete a collection")
}

func populate(owner: RememberedOwner): Unit {
    // The new objects have no stack roots after this function returns.
    owner.field = Some(RememberedValue(1))
    owner.pair = RememberedPair(Some(RememberedValue(2)), None)
    let refs: Array<?RememberedValue> = [Some(RememberedValue(3)), None, Some(RememberedValue(4))]
    refs.copyTo(owner.slots, 0, 1, refs.size)
    let pairs = [RememberedPair(None, Some(RememberedValue(5))),
        RememberedPair(Some(RememberedValue(6)), Some(RememberedValue(7)))]
    pairs.copyTo(owner.pairs, 0, 1, pairs.size)
}

func checkValue(value: ?RememberedValue, expected: Int64): Unit {
    let item = value.getOrThrow()
    if (item.id != expected || item.bytes[item.bytes.size - 1] != UInt8(expected)) {
        throw Exception("incorrect remembered value ${expected}")
    }
}

main(): Unit {
    let owner = RememberedOwner()
    // Keep the owner and destination arrays alive across the promotion age.
    for (_ in 0..5) {
        collectUnderPressure()
    }

    populate(owner)
    collectUnderPressure()
    checkValue(owner.field, 1)
    checkValue(owner.pair.first, 2)
    checkValue(owner.slots[1], 3)
    checkValue(owner.slots[3], 4)
    checkValue(owner.pairs[1].second, 5)
    checkValue(owner.pairs[2].first, 6)
    checkValue(owner.pairs[2].second, 7)

    owner.field = None
    owner.pair = RememberedPair(None, Some(RememberedValue(8)))
    owner.slots.copyTo(owner.slots, 1, 0, 3)
    owner.slots[3] = None
    owner.pairs[1] = RememberedPair(None, None)
    gc(heavy: true)

    if (owner.field.isSome() || owner.pair.first.isSome() || owner.slots[1].isSome() ||
        owner.slots[3].isSome() || owner.pairs[1].second.isSome()) {
        throw Exception("cleared references reappeared after collection")
    }
    checkValue(owner.pair.second, 8)
    checkValue(owner.slots[0], 3)
    checkValue(owner.slots[2], 4)
    checkValue(owner.pairs[2].first, 6)
    checkValue(owner.pairs[2].second, 7)
}
