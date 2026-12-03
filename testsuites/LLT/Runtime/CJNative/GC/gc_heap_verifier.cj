// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// (not Windows) RUN-EXEC: %run env cjEnableGC=1 cjEnableHeapVerify=1 MRT_LOG_HEAP_VERIFY=./heap-pre.log %run_opt %output heap-pre.log pre
// (not Windows) RUN-EXEC: %run env cjEnableGC=1 cjEnableHeapVerify=2 MRT_LOG_HEAP_VERIFY=./heap-post.log %run_opt %output heap-post.log post
// (not Windows) RUN-EXEC: %run env cjEnableGC=2 cjHeapSize=128MB cjGCThreshold=2MB cjEnableHeapVerify=3 MRT_LOG_HEAP_VERIFY=./heap-both.log %run_opt %output heap-both.log both
// (Windows) RUN-EXEC: set "cjEnableGC=1" && set "cjEnableHeapVerify=1" && set "MRT_LOG_HEAP_VERIFY=.\heap-pre.log" && %run %run_opt %output heap-pre.log pre
// (Windows) RUN-EXEC: set "cjEnableGC=1" && set "cjEnableHeapVerify=2" && set "MRT_LOG_HEAP_VERIFY=.\heap-post.log" && %run %run_opt %output heap-post.log post
// (Windows) RUN-EXEC: set "cjEnableGC=2" && set "cjHeapSize=128MB" && set "cjGCThreshold=2MB" && set "cjEnableHeapVerify=3" && set "MRT_LOG_HEAP_VERIFY=.\heap-both.log" && %run %run_opt %output heap-both.log both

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

func collectAndWait(): Unit {
    let before = getGCCount()
    for (_ in 0..200) {
        gc(heavy: true)
        sleep(5 * Duration.millisecond)
        if (getGCCount() > before) {
            return
        }
    }
    throw Exception("garbage collection did not complete")
}

func collectYoung(): Unit {
    let before = getGCCount()
    for (_ in 0..100) {
        let batch = Array<Array<UInt8>>(128, {_ => Array<UInt8>(8192, repeat: 7)})
        blackBox(batch)
        sleep(5 * Duration.millisecond)
        if (getGCCount() > before) {
            return
        }
    }
    throw Exception("allocation pressure did not trigger a collection")
}

func checkReport(path: String, mode: String): Unit {
    let log = String.fromUtf8(File.readFrom(path))
    let pre = log.contains("checkpoint=pre-GC passed complete=true errors=0")
    let post = log.contains("checkpoint=post-GC passed complete=true errors=0")
    if (pre != (mode != "post") || post != (mode != "pre") || log.contains(" failed complete=")) {
        throw Exception("unexpected heap verifier report for ${mode}: ${log}")
    }
    if (mode == "both" && !log.split("\n").any({line =>
        line.contains("old-to-young-edges=") && !line.contains("old-to-young-edges=0 ")
    })) {
        throw Exception("heap verifier did not scan any old-to-young references")
    }
}

main(args: Array<String>): Unit {
    if (args[1] == "both") {
        // Age the global root before adding a reference to a newly allocated node.
        for (_ in 0..5) {
            collectYoung()
        }
    }
    let node = VerifiedNode(2)
    globalNode.next = Some(node)
    node.next = Some(globalNode)
    let refs = Array<VerifiedNode>(4096, repeat: node)
    let entries = Array<VerifiedEntry>(32, repeat: VerifiedEntry(node, globalNode))
    let bytes = Array<UInt8>(64 * 1024, repeat: 42)
    let weak = WeakRef<VerifiedNode>(node, CleanupPolicy.EAGER)
    collectAndWait()
    if (globalNode.next.getOrThrow().id != 2 || node.next.getOrThrow().id != 1 ||
        refs[refs.size - 1].id != 2 || entries[31].alias.id != 1 ||
        bytes[bytes.size - 1] != 42 || weak.value.getOrThrow().id != 2) {
        throw Exception("collection changed the verified object graph")
    }
    checkReport(args[0], args[1])
}
