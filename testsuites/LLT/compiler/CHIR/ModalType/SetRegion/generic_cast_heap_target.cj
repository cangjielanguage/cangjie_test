// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: ../../pick_defination.py
// EXEC: %compiler %local %cmp_opt %enableFuncInlining %dumpCHIRDebug -Woff unused --output-type=staticlib %f
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_SetMemoryRegion.chirtxt" "Func @_CN7default5probeIG_" | compare %f --assert_flag=ASSERT_REGION
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_FunctionInline.chirtxt" "Func @_CN7default5checkIG_" | compare %f --assert_flag=ASSERT_INLINE
// EXEC: %compiler %local %cmp_opt %enableFuncInlining -Woff unused %f -o %output
// RUN-EXEC: %run %output
// ASSERT_REGION: scan CastToConcrete(
// ASSERT_REGION: scan-not StartRegion()
// ASSERT_REGION: scan-not EndRegion()
// ASSERT_INLINE: scan Class-_CN7default1IE& = Box(
// ASSERT_INLINE: scan-not @local?& = Box(
// ASSERT_INLINE: scan-not CastToConcrete(
// ASSERT_INLINE: scan-not StartRegion()
// ASSERT_INLINE: scan-not EndRegion()

// A modal Copyable value converted to a non-modal interface must not reserve a region.
public interface I {}

public struct S<T> <: Copyable & I {
    public S(let value: Int64) {}
    public exclave init(this @local!, value: Int64) { this.value = value }
}

public func probe<R>(value: R @local?): Bool where R <: I & Copyable {
    let viewed: I = value
    viewed is R
}

public func check<T>(value: S<T> @local?): Bool { probe(value) }

main(): Int64 {
    for (_ in 0..64) {
        let value: S<Int64> @local! = S<Int64>(42)
        if (!check(value) || value.value != 42) { return 1 }
    }
    return 0
}
