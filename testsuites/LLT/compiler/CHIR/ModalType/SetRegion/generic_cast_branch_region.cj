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
// ASSERT_REGION: scan-2 CastToConcrete(
// ASSERT_REGION: scan-1 StartRegion()
// ASSERT_REGION: scan-2 EndRegion()
// ASSERT_INLINE: scan-2 CastToConcrete(
// ASSERT_INLINE: scan-1 StartRegion()
// ASSERT_INLINE: scan-2 EndRegion()

// Two casts in one body request one region; each return must close it.
public interface I {}

public struct S<T> <: I {
    public S(let value: Int64) {}
    public exclave init(this @local!, value: Int64) { this.value = value }
}

public func probe<R>(value: R @local?, first: Bool): Bool where R <: I {
    let left: I @local? = value
    let right: I @local? = value
    if (first) { return left is R }
    return right is R
}

main(): Int64 {
    for (_ in 0..64) {
        let value: S<Int64> @local! = S<Int64>(42)
        if (!probe(value, true) || !probe(value, false) || value.value != 42) { return 1 }
    }
    return 0
}
