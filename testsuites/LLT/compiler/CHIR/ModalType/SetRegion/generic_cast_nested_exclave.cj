// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: ../../pick_defination.py
// EXEC: %compiler %local %cmp_opt %disableFuncInlining %dumpCHIRDebug -Woff unused --output-type=staticlib %f
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_SetMemoryRegion.chirtxt" "Func @_CN7default5probeIG_" | compare %f --assert_flag=ASSERT_REGION
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_ClosureConversion.chirtxt" "Func @_CN7default5probeIG_" | compare %f --assert_flag=ASSERT_OUTER
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_ClosureConversion.chirtxt" "Func @_CN7default5probeIG_HG_QlEE5innerHG_QlE" | compare %f --assert_flag=ASSERT_INNER
// EXEC: %compiler %local %cmp_opt %disableFuncInlining -Woff unused %f -o %output
// RUN-EXEC: %run %output
// ASSERT_REGION: scan CastToConcrete(
// ASSERT_REGION: scan-1 StartRegion()
// ASSERT_REGION: scan-1 EndRegion()
// ASSERT_OUTER: scan-not StartRegion()
// ASSERT_OUTER: scan-not EndRegion()
// ASSERT_INNER: scan CastToConcrete(
// ASSERT_INNER: scan-1 StartRegion()
// ASSERT_INNER: scan-1 EndRegion()

// The cast is in a nested function inside exclave. Only the nested function owns a region.
public interface I {}

public struct S<T> <: I {
    public S(let value: Int64) {}
    public exclave init(this @local!, value: Int64) { this.value = value }
}

public func probe<R>(value: R @local?): I @local? where R <: I {
    exclave {
        func inner(input: R @local?): Bool {
            let viewed: I @local? = input
            viewed is R
        }
        if (!inner(value)) { throw Exception("nested cast failed") }
        value
    }
}

main(): Int64 {
    for (_ in 0..64) {
        let value: S<Int64> @local! = S<Int64>(42)
        let viewed = probe(value)
        if (!(viewed is S<Int64>) || value.value != 42) { return 1 }
    }
    return 0
}
