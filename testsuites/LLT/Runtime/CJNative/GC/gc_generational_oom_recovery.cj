// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Keep the allocation and its implicit OOM exception path in the compiled program.
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// (not Windows) RUN-EXEC-PIPE: %run env cjEnableGC=2 cjHeapSize=32MB %run_opt %output %run_args 2>&1 | compare oom-recovery.txt
// (Linux) RUN-EXEC-PIPE: %run env cjEnableGC=1 cjHeapSize=32MB MRT_REPORT=./allocation-recovery.log %run_opt %output typed 2>&1 | compare typed-oom-recovery.txt
// (Linux) RUN-EXEC-PIPE: %mkdir oom-snapshots && %run env cjEnableGC=2 cjHeapSize=32MB cjHeapDumpOnOOM=on cjHeapDumpLog=./oom-snapshots/ %run_opt %output 2>&1 | compare oom-recovery.txt
// (Linux) RUN-EXEC-PIPE: head -c 21 oom-snapshots/cj_OOM_pid*.dat | compare oom-snapshot.txt
// (Windows) RUN-EXEC-PIPE: set "cjEnableGC=2" && set "cjHeapSize=32MB" && %run %run_opt %output %run_args 2>&1 | compare oom-recovery.txt

import std.runtime.*

let blockSize = 6 * 1024 * 1024
var retainedBlocks: ?Array<Array<UInt8>> = None

func printBlocks(label: String, blocks: Array<Array<UInt8>>): Unit {
    let edges = Array<String>(blocks.size, {i => "${blocks[i][0]}/${blocks[i][blockSize - 1]}"})
    println("${label}: ${String.join(edges, delimiter: " ")}")
}

func exerciseTypedAllocation<T>(size: Int64, value: T): Unit {
    try {
        blackBox(Array<T>(size, repeat: value))
    } catch (e: OutOfMemoryError) {
        println("typed allocation: ${e}")
        println("small allocation size: ${Array<T>(4, repeat: value).size}")
    }
}

main(args: Array<String>): Unit {
    if (args.contains("typed")) {
        let live = Array<UInt8>(18 * 1024 * 1024, repeat: 29)
        exerciseTypedAllocation(8 * 1024 * 1024, 7i16)
        exerciseTypedAllocation(4 * 1024 * 1024, 11i32)
        exerciseTypedAllocation(2 * 1024 * 1024, 17i64)
        exerciseTypedAllocation(2 * 1024 * 1024, "retained object")
        exerciseTypedAllocation(1024 * 1024, ("retained tuple", 23i64))
        println("retained bytes: ${live[live.size - 1]}")
        return
    }
    retainedBlocks = Some(Array<Array<UInt8>>(4, {i => Array<UInt8>(blockSize, repeat: UInt8(i + 1))}))
    try {
        blackBox(Array<UInt8>(2 * blockSize, repeat: 9))
    } catch (e: OutOfMemoryError) {
        println("heap allocation: ${e}")
    }
    printBlocks("retained blocks", retainedBlocks.getOrThrow())
    retainedBlocks = None
    let before = getGCCount()
    for (_ in 0..200) {
        gc(heavy: true)
        sleep(5 * Duration.millisecond)
        if (getGCCount() > before) {
            // Reclaimed regions can be reused even when they are not contiguous.
            let recovered = Array<Array<UInt8>>(3, {index => Array<UInt8>(blockSize, repeat: UInt8(index + 10))})
            printBlocks("recovered blocks", recovered)
            return
        }
    }
}

// SEPARATE-FILE: oom-recovery.txt
// ASSERT: scan heap allocation: OutOfMemoryError
// ASSERT: scan retained blocks: 1/1 2/2 3/3 4/4
// ASSERT: scan recovered blocks: 10/10 11/11 12/12
// ASSERT: scan-not An exception has occurred

// SEPARATE-FILE: typed-oom-recovery.txt
// ASSERT: scan-5 typed allocation: OutOfMemoryError
// ASSERT: scan-5 small allocation size: 4
// ASSERT: scan retained bytes: 29
// ASSERT: scan-not An exception has occurred

// SEPARATE-FILE: oom-snapshot.txt
// ASSERT: scan CANGJIE PROFILE 1.0.2
