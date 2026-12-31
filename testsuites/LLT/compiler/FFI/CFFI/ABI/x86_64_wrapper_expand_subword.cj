// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: %n.c
// EXEC: %clang %clang_shared_opt %n.c -o %cffi_output
// EXEC: %compiler %cmp_opt %cffi-link %f -o %output
// EXEC-PIPE: %pwd_to_ld_path %run %run_opt %output %run_args 2>&1 | compare %f
// EXEC: %compiler %cmp_opt %enableO2 %cffi-link %f -o %output
// EXEC-PIPE: %pwd_to_ld_path %run %run_opt %output %run_args 2>&1 | compare %f
// ASSERT: scan big_i8=25
// ASSERT: scan big_subwords=59931
// ASSERT: scan si64i8_bool_i8=89

@C
public struct Big {
    public var a: Int64
    public var b: Int64
    public init(a: Int64, b: Int64) {
        this.a = a
        this.b = b
    }
}

@C
public struct SI64I8 {
    public var a: Int64
    public var b: Int8
    public init(a: Int64, b: Int8) {
        this.a = a
        this.b = b
    }
}

foreign func get_big_i8_fn(): CFunc<(Big, Int8) -> Int64>

foreign func get_big_subwords_fn(): CFunc<(Big, UInt8, Int16, UInt16, Bool) -> Int64>

foreign func get_si64i8_bool_i8_fn(): CFunc<(SI64I8, Bool, Int8) -> Int64>

unsafe func callBigI8(f: CFunc<(Big, Int8) -> Int64>): Int64 {
    f(Big(10, 20), Int8(-5))
}

unsafe func callBigSubwords(f: CFunc<(Big, UInt8, Int16, UInt16, Bool) -> Int64>): Int64 {
    f(Big(10, 20), UInt8(200), Int16(-300), UInt16(60000), true)
}

unsafe func callSI64I8BoolI8(f: CFunc<(SI64I8, Bool, Int8) -> Int64>): Int64 {
    f(SI64I8(100, -7), true, Int8(-5))
}

unsafe main() {
    println("big_i8=${callBigI8(get_big_i8_fn())}")
    println("big_subwords=${callBigSubwords(get_big_subwords_fn())}")
    println("si64i8_bool_i8=${callSI64I8BoolI8(get_si64i8_bool_i8_fn())}")
}
