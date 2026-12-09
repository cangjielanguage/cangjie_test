// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// (not Windows) RUN-EXEC-PIPE: %run env cjEnableGC=1 cjEnableHeapVerify=1 MRT_LOG_HEAP_VERIFY=./heap-pre.log %run_opt %output heap-pre.log pre 2>&1 | compare verify-pre.txt
// (not Windows) RUN-EXEC-PIPE: %run env cjEnableGC=1 cjEnableHeapVerify=2 MRT_LOG_HEAP_VERIFY=./heap-post.log %run_opt %output heap-post.log post 2>&1 | compare verify-post.txt
// (not Windows) RUN-EXEC-PIPE: %run env cjEnableGC=2 cjHeapSize=128MB cjGCThreshold=2MB cjEnableHeapVerify=3 MRT_LOG_HEAP_VERIFY=./heap-both.log %run_opt %output heap-both.log both 2>&1 | compare verify-both.txt
// (Linux) RUN-EXEC-PIPE: %run env cjEnableGC=1 cjHeapSize=128MB cjGCThreshold=96MB cjEnableHeapVerify=1 MRT_LOG_HEAP_VERIFY=./heap-cache.log %run_opt %output heap-cache.log cache 2>&1 | compare verify-bitmap.txt
// (Linux) RUN-EXEC-PIPE: %run env cjEnableGC=1 cjEnableHeapVerify=0 MRT_LOG_HEAP_VERIFY=./heap-disabled.log %run_opt %output heap-disabled.log disabled 2>&1 | compare verify-disabled.txt
// (Linux) RUN-EXEC-PIPE: %run env cjEnableGC=1 cjBackupGCInterval=1ms MRT_REPORT=./heap-backup.log %run_opt %output heap-backup.log backup 2>&1 | compare backup-gc.txt
// (Windows) RUN-EXEC-PIPE: set "cjEnableGC=1" && set "cjEnableHeapVerify=1" && set "MRT_LOG_HEAP_VERIFY=.\heap-pre.log" && %run %run_opt %output heap-pre.log pre 2>&1 | compare verify-pre.txt
// (Windows) RUN-EXEC-PIPE: set "cjEnableGC=1" && set "cjEnableHeapVerify=2" && set "MRT_LOG_HEAP_VERIFY=.\heap-post.log" && %run %run_opt %output heap-post.log post 2>&1 | compare verify-post.txt
// (Windows) RUN-EXEC-PIPE: set "cjEnableGC=2" && set "cjHeapSize=128MB" && set "cjGCThreshold=2MB" && set "cjEnableHeapVerify=3" && set "MRT_LOG_HEAP_VERIFY=.\heap-both.log" && %run %run_opt %output heap-both.log both 2>&1 | compare verify-both.txt

import std.fs.*
import std.ref.*
import std.runtime.*

class VerifiedNode {
    let id: Int64
    var next: ?VerifiedNode = None

    init(id: Int64) {
        this.id = id
    }
}

struct VerifiedEntry {
    let node: VerifiedNode
    let alias: VerifiedNode

    init(node: VerifiedNode, alias: VerifiedNode) {
        this.node = node
        this.alias = alias
    }
}

let globalNode = VerifiedNode(1)

func collectAndWait(trigger!: () -> Unit = { => gc(heavy: true) }): Bool {
    let before = getGCCount()
    for (_ in 0..200) {
        trigger()
        sleep(5 * Duration.millisecond)
        if (getGCCount() > before) {
            return true
        }
    }
    false
}

func collectYoung(): Bool {
    collectAndWait(trigger: { => blackBox(Array<Array<UInt8>>(128, {_ => Array<UInt8>(8192, repeat: 7)})) })
}

func exerciseBitmapCache(path: Path): Unit {
    // Keep small allocations live across enough pages to exceed the verifier's bitmap cache.
    let blockSize = 3584
    let blocks = Array<Array<UInt8>>(20_000, {i => Array<UInt8>(blockSize, repeat: UInt8(i % 251))})
    if (!collectAndWait() || !collectAndWait()) {
        return
    }
    let intact = (0..blocks.size).iterator().all({i =>
        blocks[i][0] == UInt8(i % 251) && blocks[i][blockSize - 1] == UInt8(i % 251)
    })
    println("verified bitmap blocks: ${intact}")
    println(String.fromUtf8(File.readFrom(path)))
}

main(args: Array<String>): Unit {
    let path = Path(args[0])
    let mode = args[1]
    if (mode == "cache") {
        exerciseBitmapCache(path)
        return
    }
    if (mode == "backup") {
        if (collectAndWait(trigger: { => sleep(20 * Duration.millisecond) })) {
            println(String.fromUtf8(File.readFrom(path)))
        }
        return
    }
    if (mode == "both") {
        // Age the global root before adding a reference to a newly allocated node.
        for (_ in 0..5) {
            if (!collectYoung()) {
                return
            }
        }
    }
    let node = VerifiedNode(2)
    globalNode.next = Some(node)
    node.next = Some(globalNode)
    let refs = Array<VerifiedNode>(4096, repeat: node)
    let entries = Array<VerifiedEntry>(32, repeat: VerifiedEntry(node, globalNode))
    let bytes = Array<UInt8>(64 * 1024, repeat: 42)
    let weak = WeakRef<VerifiedNode>(node, CleanupPolicy.EAGER)
    if (collectAndWait()) {
        println("verified graph: ${globalNode.next.getOrThrow().id}, ${node.next.getOrThrow().id}, " +
            "${refs[refs.size - 1].id}, ${entries[31].alias.id}, ${bytes[bytes.size - 1]}, ${weak.value.getOrThrow().id}")
        if (exists(path)) {
            println(String.fromUtf8(File.readFrom(path)))
        }
    }
}

// SEPARATE-FILE: verify-pre.txt
// ASSERT: scan-not An exception has occurred
// ASSERT: scan-not failed complete=
// ASSERT: scan checkpoint=pre-GC passed complete=true errors=0
// ASSERT: scan-not checkpoint=post-GC
// ASSERT: scan verified graph: 2, 1, 2, 1, 42, 2

// SEPARATE-FILE: verify-post.txt
// ASSERT: scan-not An exception has occurred
// ASSERT: scan-not failed complete=
// ASSERT: scan checkpoint=post-GC passed complete=true errors=0
// ASSERT: scan-not checkpoint=pre-GC
// ASSERT: scan verified graph: 2, 1, 2, 1, 42, 2

// SEPARATE-FILE: verify-both.txt
// ASSERT: scan-not An exception has occurred
// ASSERT: scan-not failed complete=
// ASSERT: scan checkpoint=pre-GC passed complete=true errors=0
// ASSERT: scan checkpoint=post-GC passed complete=true errors=0
// ASSERT: regex old-to-young-edges=[1-9][0-9]*
// ASSERT: scan verified graph: 2, 1, 2, 1, 42, 2

// SEPARATE-FILE: verify-bitmap.txt
// ASSERT: scan-not An exception has occurred
// ASSERT: scan-not failed complete=
// ASSERT: scan checkpoint=pre-GC passed complete=true errors=0
// ASSERT: scan-not checkpoint=post-GC
// ASSERT: regex (?s)checkpoint=pre-GC passed.*checkpoint=pre-GC passed
// ASSERT: scan verified bitmap blocks: true

// SEPARATE-FILE: verify-disabled.txt
// ASSERT: scan-not An exception has occurred
// ASSERT: scan-not failed complete=
// ASSERT: scan-not checkpoint=
// ASSERT: scan verified graph: 2, 1, 2, 1, 42, 2

// SEPARATE-FILE: backup-gc.txt
// ASSERT: scan-not An exception has occurred
// ASSERT: scan-not failed complete=
// ASSERT: scan GCReason: backup
