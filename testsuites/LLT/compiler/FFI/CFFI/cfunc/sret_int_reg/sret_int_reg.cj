// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.
// DEPENDENCE: %n.c
// EXEC: %clang %clang_shared_opt %n.c -o %cffi_output
// EXEC: %compiler %cmp_opt_chir2hlir %f %cffi-link -o %output
// EXEC-PIPE: %pwd_to_ld_path %run %run_opt %output %run_args 2>&1 | compare %f
// EXEC: %compiler %cmp_opt_chir2hlir %enableO2 %f %cffi-link -o %output
// EXEC-PIPE: %pwd_to_ld_path %run %run_opt %output %run_args 2>&1 | compare %f
// ASSERT: scan sret int reg pass

@C
public struct Big24 {
    public var a: Int64 = 0
    public var b: Int64 = 0
    public var c: Int64 = 0
}

@C
public struct Big16 {
    public var x: Int64 = 100
    public var y: Int64 = 200
}

@C
public struct Mixed16 {
    public var x: Int64 = 77
    public var d: Float64 = 88.0
}

@C
public func cj_sret_big16(a1: Int64, a2: Int64, a3: Int64, a4: Int64, b16: Big16, a5: Int64): Big24 {
    var r = Big24()
    r.a = a1 + a2 + a3 + a4
    r.b = b16.x + b16.y
    r.c = a5
    return r
}

foreign func c_sret_big16(a1: Int64, a2: Int64, a3: Int64, a4: Int64, b16: Big16, a5: Int64): Big24
foreign func c_invoke_cj_sret_big16(fn: CFunc<(Int64, Int64, Int64, Int64, Big16, Int64) -> Big24>): Big24
foreign func c_sret_mixed16(a1: Int64, a2: Int64, a3: Int64, a4: Int64, a5: Int64, m: Mixed16): Big24
foreign func c_nosret_big16(a1: Int64, a2: Int64, a3: Int64, a4: Int64, b16: Big16, a5: Int64): Int64
foreign func c_nosret_mixed16(a1: Int64, a2: Int64, a3: Int64, a4: Int64, a5: Int64, m: Mixed16): Int64

unsafe main(): Int64 {
    var passed = true

    let r1 = c_sret_big16(1, 2, 3, 4, Big16(), 555)
    if (r1.a != 10 || r1.b != 300 || r1.c != 555) {
        println("c_sret_big16 failed: ${r1.a} ${r1.b} ${r1.c}")
        passed = false
    }

    let r2 = c_invoke_cj_sret_big16(cj_sret_big16)
    if (r2.a != 10 || r2.b != 300 || r2.c != 555) {
        println("cj_sret_big16 failed: ${r2.a} ${r2.b} ${r2.c}")
        passed = false
    }

    let r3 = c_sret_mixed16(1, 2, 3, 4, 5, Mixed16())
    if (r3.a != 15 || r3.b != 77 || r3.c != 88) {
        println("c_sret_mixed16 failed: ${r3.a} ${r3.b} ${r3.c}")
        passed = false
    }

    let r4 = c_nosret_big16(1, 2, 3, 4, Big16(), 555)
    if (r4 != 865) {
        println("c_nosret_big16 failed: ${r4}")
        passed = false
    }

    let r5 = c_nosret_mixed16(1, 2, 3, 4, 5, Mixed16())
    if (r5 != 180) {
        println("c_nosret_mixed16 failed: ${r5}")
        passed = false
    }

    if (passed) {
        println("sret int reg pass")
        return 0
    }
    return 1
}
