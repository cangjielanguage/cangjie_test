// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: ../../pick_defination.py
// EXEC: %compiler %local %cmp_opt %enableFuncInlining %dumpCHIRDebug -Woff unused --output-type=staticlib %f
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_SetMemoryRegion.chirtxt" "Func @_CN7default5probeIG_" | compare %f --assert_flag=ASSERT_REGION
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_FunctionInline.chirtxt" "Func @_CN7default5probeIG_" | compare %f --assert_flag=ASSERT_INLINE
// EXEC: %compiler %local %cmp_opt %enableFuncInlining -Woff unused %f -o %output
// RUN-EXEC: %run %output
// ASSERT_REGION: scan CastToConcrete(
// ASSERT_REGION: scan-1 StartRegion()
// ASSERT_REGION: scan-6 EndRegion()
// ASSERT_INLINE: scan-1 CastToConcrete(
// ASSERT_INLINE: scan-1 StartRegion()
// ASSERT_INLINE: scan-4 EndRegion()

// Normal return, early return and caught exception must run finally and close the region.
// SetMemoryRegion also sees two unreachable Exit placeholders; cleanup removes them before inlining.
public interface I {}

public struct S<T> <: I {
    public S(let value: Int64) {}
    public exclave init(this @local!, value: Int64) { this.value = value }
}

var completed: Int64 = 0

public func probe<R>(value: R @local?, action: Int64): Bool where R <: I {
    let viewed: I @local? = value
    try {
        if (action == 1) { throw Exception("expected") }
        if (action == 2) { return viewed is R }
        return viewed is R
    } catch (e: Exception) {
        if (e.message != "expected") { return false }
        return viewed is R
    } finally {
        completed++
    }
}

main(): Int64 {
    for (_ in 0..64) {
        let value: S<Int64> @local! = S<Int64>(42)
        for (action in 0..3) {
            if (!probe(value, action) || value.value != 42) { return 1 }
        }
    }
    if (completed != 192) { return 1 }
    return 0
}
