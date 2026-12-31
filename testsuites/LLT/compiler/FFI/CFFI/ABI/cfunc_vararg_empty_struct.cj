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
// ASSERT: scan empty_f32=335
// ASSERT: scan empty_i8=5
// ASSERT: scan two_empty=59940

@C
struct Empty {}

@C
struct OnlyZeroVA {
    public var z: VArray<Int64, $0> = []
}

foreign func c_vararg_empty_f32(e: Empty, tag: Int32, ...): Int64

foreign func c_vararg_empty_i8(e: Empty, tag: Int32, ...): Int64

foreign func c_vararg_two_empty_ints(e: Empty, z: OnlyZeroVA, iFixed: Int8, fFixed: Float32, tag: Int32, ...): Int64

unsafe main() {
    let e = Empty()
    let z = OnlyZeroVA()
    println("empty_f32=${c_vararg_empty_f32(e, 10, Float32(3.25))}")
    println("empty_i8=${c_vararg_empty_i8(e, 10, Int8(-5))}")
    println("two_empty=${c_vararg_two_empty_ints(e, z, Int8(-3), Float32(1.5), 7, Int8(-5), UInt8(200), Int16(-300), UInt16(60000), true, Float32(2.5))}")
}
