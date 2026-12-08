// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// (Linux and CJNATIVE) EXEC: %compiler %cmp_opt %f -o %output
// (Linux and CJNATIVE) RUN-EXEC-PIPE: %run env cjEnableGC=1 %run_opt %output %run_args 2>&1 | compare %f
// ASSERT: scan collection completed: true
// ASSERT: scan e: 2
// ASSERT: scan removed handle resolves: false
// ASSERT: scan reused handle: true, value: 4
// ASSERT: scan-not An exception has occurred
import std.interop.*
import std.runtime.*

class TestInteropContext <: InteropContext {
    init() {
        super({a: ExportedRef, b: ForeignProxy => return })
    }
    public operator func == (data:InteropContext): Bool {
        return true
    }
}

class MockObj {
    init(input : Int32) {
        f = input
    }

    func Get(): Int32 {
        return f
    }
    private let f : Int32
}

var testInteropContext = TestInteropContext()
class TestExportedRef <: ExportedRef {
    init(obj : MockObj, context : InteropContext) {
        super(obj, context)
        validateHandle()
    }
    public func GetHandle(): UInt64 { return handle }
    public func GetMock(): MockObj {
        match (ref as MockObj) {
            case Some(v) => return v
            case None => return MockObj(3)
        }
    }
}

func readValue(handle: UInt64): Int32 {
    (ExportTable.getExportedRef(handle).getOrThrow() as TestExportedRef).getOrThrow().GetMock().Get()
}

main(): Unit {
    let handle = TestExportedRef(MockObj(2), testInteropContext).GetHandle()
    try {
        let before = getGCCount()
        gc(heavy: true)
        for (_ in 0..400) {
            if (getGCCount() > before) {
                break
            }
            sleep(5 * Duration.millisecond)
        }
        println("collection completed: ${getGCCount() > before}")
        ExportTable.crossAccessBarrier(handle)
        println("e: ${readValue(handle)}")
    } finally {
        ExportTable.removeExportedRef(handle)
    }
    println("removed handle resolves: ${ExportTable.getExportedRef(handle).isSome()}")
    let replacement = TestExportedRef(MockObj(4), testInteropContext).GetHandle()
    println("reused handle: ${replacement == handle}, value: ${readValue(replacement)}")
    ExportTable.removeExportedRef(replacement)
}
