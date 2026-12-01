// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// (not Windows) RUN-EXEC: %run env cjEnableGC=2 cjHeapSize=96MB cjGCThreshold=4MB %run_opt %output %run_args
// (Windows) RUN-EXEC: set "cjEnableGC=2" && set "cjHeapSize=96MB" && set "cjGCThreshold=4MB" && %run %run_opt %output %run_args

import std.runtime.*

func checkBlocks(blocks: Array<?Array<UInt8>>, stride: Int64): Unit {
    for (i in 0..blocks.size : stride) {
        let block = blocks[i].getOrThrow()
        if (block[0] != UInt8(i % 251) || block[block.size - 1] != UInt8(i % 251)) {
            throw Exception("retained block ${i} changed during collection")
        }
    }
}

main(): Unit {
    // Keep allocations live until the combined occupancy triggers the mixed collector.
    let count = getGCCount()
    let blocks = Array<?Array<UInt8>>(960, repeat: None)
    for (i in 0..blocks.size) {
        let size = if (i % 2 == 0) { 8 * 1024 } else { 128 * 1024 }
        blocks[i] = Some(Array<UInt8>(size, repeat: UInt8(i % 251)))
    }
    for (_ in 0..400) {
        if (getGCCount() > count) {
            break
        }
        sleep(5 * Duration.millisecond)
    }
    if (getGCCount() <= count) {
        throw Exception("allocation pressure did not trigger a collection")
    }
    checkBlocks(blocks, 1)

    let usedBeforeRelease = getUsedHeapSize()
    for (i in 1..blocks.size : 2) {
        blocks[i] = None
    }
    let minimumReclaimed = 16 * 1024 * 1024
    for (_ in 0..400) {
        if (usedBeforeRelease - getUsedHeapSize() >= minimumReclaimed) {
            break
        }
        gc(heavy: true)
        sleep(5 * Duration.millisecond)
    }
    if (usedBeforeRelease - getUsedHeapSize() < minimumReclaimed) {
        throw Exception("collection did not reclaim the released blocks")
    }
    checkBlocks(blocks, 2)
}
