// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %f -o %output
// RUN-EXEC-PIPE: %run env DumpStackDepth=64 %run_opt %output %run_args 2>&1 | compare snapshot.txt
// (Linux and x86) RUN-EXEC-PIPE: %run env cjHeapSize=5GB DumpStackDepth=1 %run_opt %output %run_args 2>&1 | compare snapshot-wide.txt
// (Linux) RUN-EXEC-PIPE: %run env MRT_LOG_PATH=./snapshot-signal.log %run_opt %output failures 2>&1 | compare snapshot-signal.txt

import std.fs.*
import std.env.*
import std.posix.{SIGUSR1, kill}
import std.runtime.*
import std.sync.*

foreign func CJ_MCC_DumpCJHeapData(fd: Int32): Bool
foreign func CJ_MRT_DumpHeapSnapshot(fd: Int32): Unit

let snapshotFinalizerStarted = AtomicInt64(0)

class SnapshotNode {
    let id: Int64
    var next: ?SnapshotNode
    let payload: Array<UInt8>

    init(id: Int64) {
        this.id = id
        this.next = None
        this.payload = Array<UInt8>(32, repeat: UInt8(id % 251))
    }

    init(id: Int64, next: ?SnapshotNode) {
        this.id = id
        this.next = next
        this.payload = Array<UInt8>(32, repeat: UInt8(id % 251))
    }
}

class SnapshotBlockingFinalizer {
    let node = SnapshotNode(9000)

    ~init() {
        snapshotFinalizerStarted.store(1)
    }
}

struct SnapshotRecord {
    let value: Int32
    let node: ?SnapshotNode

    init(value: Int32, node: ?SnapshotNode) {
        this.value = value
        this.node = node
    }
}

var snapshotGlobalRoot: ?SnapshotNode = SnapshotNode(1)

func dumpTo(path: String, compilerCall: Bool): Bool {
    var result = false
    try (file = File(Path(path), ReadWrite)) {
        let fd = Int32(file.fileDescriptor.fileHandle)
        if (compilerCall) {
            result = unsafe { CJ_MCC_DumpCJHeapData(fd) }
        } else {
            unsafe { CJ_MRT_DumpHeapSnapshot(fd) }
            result = true
        }
    }
    return result
}

func printHeader(path: String): Unit {
    let size = "CANGJIE PROFILE 1.0.2".size
    let header = Array<UInt8>(size + 5, repeat: 0)
    try (file = File(Path(path), Read)) {
        let read = file.read(header)
        println("${path}: ${String.fromUtf8(header[0..size])}, " +
            "ID width: ${header[size + 1..header.size]}, separator: ${header[size]}, bytes: ${read}")
    }
    remove(path)
}

func waitForSnapshotSignal(completed: () -> Bool): Bool {
    if (kill(Int32(getProcessId()), SIGUSR1) != 0) {
        return false
    }
    for (_ in 0..400) {
        if (completed()) {
            return true
        }
        sleep(5 * Duration.millisecond)
    }
    false
}

func exerciseSignalOutputFailure(): Unit {
    let path = Path("item_data.dat")
    let logPath = Path("snapshot-signal.log")
    // A directory at the output path prevents the snapshot from being renamed.
    Directory.create(path)
    try {
        if (waitForSnapshotSignal({ =>
            exists(logPath) &&
            String.fromUtf8(File.readFrom(logPath)).contains("Fail to rename file when dump heap data finished")
        })) {
            println(String.fromUtf8(File.readFrom(logPath)))
        }
    } finally {
        remove(path)
        removeIfExists(Path("item_data.dat.cache"))
    }
}

main(args: Array<String>): Unit {
    if (args.contains("failures")) {
        // /dev/full opens successfully and reports ENOSPC when written.
        dumpTo("/dev/full", false)
        exerciseSignalOutputFailure()
    }
    let head = SnapshotNode(2, snapshotGlobalRoot)
    snapshotGlobalRoot = head
    let bools = Array<Bool>(32, repeat: true)
    let shorts = Array<Int16>(64, repeat: 16)
    let ints = Array<Int32>(64, repeat: 32)
    let longs = Array<Int64>(64, repeat: 64)
    let objects = Array<SnapshotNode>(128, {index => SnapshotNode(Int64(index + 100), head)})
    let records = Array<SnapshotRecord>(128, {index => SnapshotRecord(Int32(index), objects[index])})
    let largeShorts = Array<Int16>(40000, repeat: 7)
    let largeInts = Array<Int32>(20000, repeat: 11)
    let largeObjects = Array<SnapshotNode>(10000, {index => objects[index % objects.size]})
    let largeRecords = Array<SnapshotRecord>(10000,
        {index => SnapshotRecord(Int32(index), objects[index % objects.size])})

    let pinned = Array<Int32>(256, repeat: 99)
    let pinnedHandle = unsafe { acquireArrayRawData(pinned) }

    blackBox(SnapshotBlockingFinalizer().node.id)
    for (_ in 0..100) {
        gc(heavy: true)
        if (snapshotFinalizerStarted.load() == 1) {
            break
        }
        sleep(Duration.millisecond)
    }

    try {
        let invalid = unsafe { CJ_MCC_DumpCJHeapData(-1) }
        let compilerDump = dumpTo("./runtime_heap_compiler.dat", true)
        dumpTo("./runtime_heap_api.dat", false)
        println("compiler dump: ${compilerDump}, invalid descriptor: ${invalid}")
    } finally {
        unsafe { releaseArrayRawData(pinnedHandle) }
    }
    printHeader("./runtime_heap_compiler.dat")
    printHeader("./runtime_heap_api.dat")
    let signalOutput = "item_data.dat"
    if (waitForSnapshotSignal({ => exists(Path(signalOutput)) })) {
        printHeader(signalOutput)
    }

    blackBox(bools[0])
    blackBox(shorts[0])
    blackBox(ints[0])
    blackBox(longs[0])
    blackBox(records[0].value)
    blackBox(largeShorts[0])
    blackBox(largeInts[0])
    blackBox(largeObjects[0].id)
    blackBox(largeRecords[0].value)
    blackBox(pinned[0])
    println("runtime heap snapshot coverage pass")
}

// SEPARATE-FILE: snapshot.txt
// ASSERT: scan runtime heap snapshot coverage pass
// ASSERT: scan-not An exception has occurred
// ASSERT: scan compiler dump: true, invalid descriptor: false
// ASSERT: scan-3 CANGJIE PROFILE 1.0.2, ID width: [0, 0, 0, 4], separator: 0, bytes: 26

// SEPARATE-FILE: snapshot-wide.txt
// ASSERT: scan runtime heap snapshot coverage pass
// ASSERT: scan-not An exception has occurred
// ASSERT: scan compiler dump: true, invalid descriptor: false
// ASSERT: scan-3 CANGJIE PROFILE 1.0.2, ID width: [0, 0, 0, 8], separator: 0, bytes: 26

// SEPARATE-FILE: snapshot-signal.txt
// ASSERT: scan runtime heap snapshot coverage pass
// ASSERT: scan-not An exception has occurred
// ASSERT: scan compiler dump: true, invalid descriptor: false
// ASSERT: scan-3 CANGJIE PROFILE 1.0.2, ID width: [0, 0, 0, 4], separator: 0, bytes: 26
// ASSERT: scan Fail to rename file when dump heap data finished
