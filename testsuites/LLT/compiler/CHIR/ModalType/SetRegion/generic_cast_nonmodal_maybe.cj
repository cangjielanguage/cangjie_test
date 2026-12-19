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

// A non-modal, non-Copyable generic value uses a heap box before widening to local?.
public interface I {}

public struct S<T> <: I {
    public S(let value: Int64) {}
    public exclave init(this @local!, value: Int64) { this.value = value }
}

public func probe<R>(value: R): Bool where R <: I {
    let viewed: I @local? = value
    viewed is R
}

public func check<T>(value: S<T>): Bool { probe(value) }

main(): Int64 {
    for (_ in 0..64) {
        if (!check(S<Int64>(42)) || !check(S<String>(7))) { return 1 }
    }
    return 0
}
