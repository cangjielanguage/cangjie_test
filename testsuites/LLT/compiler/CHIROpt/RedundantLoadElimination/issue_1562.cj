/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 0
// Regression for cangjie_compiler #1562: CPointer 写入后复用旧加载.
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// EXEC: %run %output | compare %f
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// EXEC: %run %output | compare %f
// ASSERT: scan-full testCPointerAlias: 109\ntestCPointerStoreAlias: 99\ntestForeignWrite: 109\ntestForeignWriteAfterStore: 119\ntestNestedStruct: 109\n

foreign func memcpy(dst: CPointer<Unit>, src: CPointer<Unit>, n: UIntNative): CPointer<Unit>

func testForeignWrite(): Int64 {
    var x: Int64 = 10
    var y: Int64 = 99
    unsafe {
        let p = CPointer<Int64>(inout x)
        let q = CPointer<Int64>(inout y)
        let before = x
        memcpy(CPointer<Unit>(p), CPointer<Unit>(q), 8)
        return before + x
    }
}

func testForeignWriteAfterStore(): Int64 {
    var x: Int64 = 10
    var y: Int64 = 99
    unsafe {
        let p = CPointer<Int64>(inout x)
        let q = CPointer<Int64>(inout y)
        // A later local store must not make the escaped location trackable again.
        x = 20
        let before = x
        memcpy(CPointer<Unit>(p), CPointer<Unit>(q), 8)
        return before + x
    }
}

func testCPointerAlias(): Int64 {
    var x: Int64 = 10
    unsafe {
        let p = CPointer<Int64>(inout x)
        let a = x
        p.write(99)
        let b = x
        return a + b
    }
}

func testCPointerStoreAlias(): Int64 {
    var x: Int64 = 10
    unsafe {
        let p = CPointer<Int64>(inout x)
        p.write(99)
        let b = x
        return b
    }
}

struct Inner {
    var x: Int64 = 10
    public mut func setX(v: Int64): Unit {
        x = v
    }
}

struct Outer {
    var inner: Inner = Inner()
}

func testNestedStruct(): Int64 {
    var o = Outer()
    let a = o.inner.x
    o.inner.setX(99)
    let b = o.inner.x
    return a + b
}

main() {
    println("testCPointerAlias: ${testCPointerAlias()}")
    println("testCPointerStoreAlias: ${testCPointerStoreAlias()}")
    println("testForeignWrite: ${testForeignWrite()}")
    println("testForeignWriteAfterStore: ${testForeignWriteAfterStore()}")
    println("testNestedStruct: ${testNestedStruct()}")
}
