// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.
// DEPENDENCE: %n.c
// EXEC: %clang %clang_shared_opt %n.c -o %cffi_output
// EXEC: %compiler %cmp_opt_chir2hlir %f %cffi-link -o %output
// EXEC-PIPE: %pwd_to_ld_path %run %run_opt %output %run_args 2>&1 | compare %f
// ASSERT: scan hfa varray pass

@C
public struct Vec3d {
    public var v: VArray<Float64, $3> = [1.5, 2.5, 3.5]
}

@C
public struct Pair {
    public var v: VArray<Float32, $2> = [1.0, 2.0]
}

@C
public struct Vec4f {
    public var first: Pair = Pair()
    public var second: Pair = Pair()
}

@C
public struct Vec5d {
    public var v: VArray<Float64, $5> = [1.0, 2.0, 3.0, 4.0, 5.0]
}

@C
public struct Int3 {
    public var v: VArray<Int64, $3> = [10, 20, 30]
}

@C
public struct ZeroArr {
    public var a: VArray<Float64, $1> = [1.0]
    public var z: VArray<Float64, $0> = []
    public var b: Float64 = 2.0
}

@C
public struct ZeroMid {
    public var a: Float64 = 1.0
    public var z: VArray<Float64, $0> = []
    public var b: Float64 = 2.0
}

foreign func sum_vec3d(x: Vec3d): Float64
foreign func make_vec3d(a: Float64, b: Float64, c: Float64): Vec3d
foreign func round_trip_vec4f(x: Vec4f): Vec4f
foreign func sum_vec5d(x: Vec5d): Float64
foreign func sum_int3(x: Int3): Int64
foreign func sum_zero_arr(s: ZeroArr, x: UInt64, y: UInt64): Float64
foreign func sum_zero_mid(s: ZeroMid, x: UInt64, y: UInt64): Float64

unsafe main(): Int64 {
    var passed = true

    if (sum_vec3d(Vec3d()) != 7.5) {
        println("sum_vec3d failed")
        passed = false
    }

    let made = make_vec3d(1.5, 2.5, 3.5)
    if (made.v[0] != 1.5 || made.v[1] != 2.5 || made.v[2] != 3.5) {
        println("make_vec3d failed")
        passed = false
    }

    if (sum_vec3d(made) != 7.5) {
        println("sum_vec3d(made) failed")
        passed = false
    }

    let roundTripped = round_trip_vec4f(Vec4f())
    if (roundTripped.first.v[0] != Float32(2.0) || roundTripped.first.v[1] != Float32(4.0) ||
        roundTripped.second.v[0] != Float32(4.0) || roundTripped.second.v[1] != Float32(6.0)) {
        println("round_trip_vec4f failed")
        passed = false
    }

    if (sum_vec5d(Vec5d()) != 15.0) {
        println("sum_vec5d failed")
        passed = false
    }

    if (sum_int3(Int3()) != 60) {
        println("sum_int3 failed")
        passed = false
    }

    if (sum_zero_arr(ZeroArr(), 10.0.toBits(), 20.0.toBits()) != 3.0) {
        println("sum_zero_arr failed")
        passed = false
    }

    if (sum_zero_mid(ZeroMid(), 10.0.toBits(), 20.0.toBits()) != 3.0) {
        println("sum_zero_mid failed")
        passed = false
    }

    if (passed) {
        println("hfa varray pass")
        return 0
    }
    return 1
}
