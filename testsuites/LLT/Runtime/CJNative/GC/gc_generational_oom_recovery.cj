// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Keep the allocation and its implicit OOM exception path in the compiled program.
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// (not Windows) RUN-EXEC: %run env cjEnableGC=2 cjHeapSize=32MB %run_opt %output %run_args
// (Windows) RUN-EXEC: set "cjEnableGC=2" && set "cjHeapSize=32MB" && %run %run_opt %output %run_args

import std.runtime.*

let blockSize = 6 * 1024 * 1024
var retainedBlocks: ?Array<Array<UInt8>> = None

func fillHeap(): Unit {
    retainedBlocks = Some(Array<Array<UInt8>>(4, {index => Array<UInt8>(blockSize, repeat: UInt8(index + 1))}))
    var exhausted = false
    try {
        blackBox(Array<UInt8>(2 * blockSize, repeat: 9))
    } catch (_: OutOfMemoryError) {
        exhausted = true
    }
    let retained = retainedBlocks.getOrThrow()
    for (i in 0..retained.size) {
        if (retained[i][0] != UInt8(i + 1) || retained[i][blockSize - 1] != UInt8(i + 1)) {
            throw Exception("live block changed during allocation retries")
        }
    }
    if (!exhausted) {
        throw Exception("allocation beyond the configured heap succeeded")
    }
}

main(): Unit {
    fillHeap()
    retainedBlocks = None
    let before = getGCCount()
    for (_ in 0..200) {
        gc(heavy: true)
        sleep(5 * Duration.millisecond)
        if (getGCCount() > before) {
            // Reclaimed regions can be reused even when they are not contiguous.
            let recovered = Array<Array<UInt8>>(3, {index => Array<UInt8>(blockSize, repeat: UInt8(index + 10))})
            for (i in 0..recovered.size) {
                if (recovered[i][0] != UInt8(i + 10) || recovered[i][blockSize - 1] != UInt8(i + 10)) {
                    throw Exception("incorrect contents after heap recovery")
                }
            }
            return
        }
    }
    throw Exception("garbage collection did not complete after allocation failure")
}
