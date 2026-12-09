// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// The 4KB local region limit must reject oversized allocations.
// EXEC: %compiler %local %cmp_opt %disableFuncInlining %f -o %output
// RUN-EXEC-PIPE: export cjLocalRegionMaxSize=4KB && %run %run_opt %output %run_args 2>&1 | compare local-region-recovery.txt
// (Linux and x86) RUN-EXEC-PIPE: %run env cjLocalRegionMaxSize=4KB MRT_LOG_LOCAL_REGION=./local-region.log MRT_LOG_FILE_SIZE=1KB %run_opt %output %run_args 2>&1 | compare local-region-recovery.txt
// (Linux and x86) RUN-EXEC-PIPE: %cat local-region.log | compare local-region-log.txt

import std.sync.*

var finalized = 0

class LocalEntry {
    let value = 17
    exclave init(this @local!) {}
}

class FinalizedEntry {
    let value = 23
    exclave init(this @local!) {}
    ~init(this @local?) { finalized += value }
}

func localEntry(): Int64 { (LocalEntry() @local!).value }

func finalizedEntry(): Int64 { (FinalizedEntry() @local!).value }

func referenceArray(): Int64 {
    let values: Array<?LocalEntry> @local! = Array<?LocalEntry>(4, repeat: None) @local!
    println("recovered reference present: ${values[3].isSome()}")
    values.size
}

func recordArray(): Int64 {
    (Array<(Int64, Int64)>(4, repeat: (31, 37)) @local!)[3][1]
}

func printLimitError(allocate: () -> Int64): Unit {
    try {
        allocate()
    } catch (e: LocalRegionOutOfMemoryError) {
        println("caught ${e}")
    }
}

main(): Unit {
    printLimitError({ => (Array<UInt8>(8192, {i => UInt8(i % 251)}) @local!).size })
    printLimitError({ => (Array<Int16>(4096, {i => Int16(i)}) @local!).size })
    printLimitError({ => (Array<Int32>(2048, {i => Int32(i)}) @local!).size })
    printLimitError({ => (Array<Int64>(1024, {i => i}) @local!).size })

    let ready = SyncCounter(1)
    let release = SyncCounter(1)
    let holder = spawn {
        let values: Array<UInt8> @local! = Array<UInt8>(1024, repeat: 31) @local!
        ready.dec()
        release.waitUntilZero(timeout: 10 * Duration.second)
        println("holder released: ${release.count == 0}, value: ${values[1023]}")
    }
    try {
        ready.waitUntilZero(timeout: 10 * Duration.second)
        if (ready.count != 0) {
            return
        }
        for (allocate in [localEntry, finalizedEntry, referenceArray, recordArray]) {
            printLimitError(allocate)
        }
        println("finalizer before recovery: ${finalized}")
    } finally {
        release.dec()
        holder.get(10 * Duration.second)
    }
    println("recovered local allocations: ${localEntry()}, ${finalizedEntry()}, ${referenceArray()}, ${recordArray()}")
    println("recovered finalizer: ${finalized}")
}

// SEPARATE-FILE: local-region-recovery.txt
// ASSERT: scan-8 caught LocalRegionOutOfMemoryError
// ASSERT: scan finalizer before recovery: 0
// ASSERT: scan holder released: true, value: 31
// ASSERT: scan recovered local allocations: 17, 23, 4, 37
// ASSERT: scan recovered finalizer: 23
// ASSERT: scan recovered reference present: false
// ASSERT: scan-not An exception has occurred

// SEPARATE-FILE: local-region-log.txt
// ASSERT: scan native local memory limit reached
