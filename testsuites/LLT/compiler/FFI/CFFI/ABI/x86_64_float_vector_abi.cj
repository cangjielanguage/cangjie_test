// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: %n.c
// EXEC: %clang %clang_shared_opt %n.c -o %cffi_output
// EXEC: %compiler %cmp_opt %cffi-link %f -o %output
// EXEC-PIPE: %pwd_to_ld_path %run %run_opt %output %run_args | compare %f
// EXEC: %compiler %cmp_opt %enableO2 %cffi-link %f -o %output
// EXEC-PIPE: %pwd_to_ld_path %run %run_opt %output %run_args | compare %f
// ASSERT: scan s2_s4=68 s3=95
// ASSERT: scan r9d=271 r10=210 r7f=178 rrev=301 rmix=225
// ASSERT: scan ret=3,4|5,6,7|8,9,10 cb=0

@C
struct S2 {
    public var x: Float32
    public var y: Float32
    public init(x: Float32, y: Float32) {
        this.x = x
        this.y = y
    }
}

@C
struct S3 {
    public var x: Float32
    public var y: Float32
    public var z: Float32
    public init(x: Float32, y: Float32, z: Float32) {
        this.x = x
        this.y = y
        this.z = z
    }
}

@C
struct S4 {
    public var x: Float32
    public var y: Float32
    public var z: Float64
    public init(x: Float32, y: Float32, z: Float64) {
        this.x = x
        this.y = y
        this.z = z
    }
}

@C
struct S4Rev {
    public var z: Float64
    public var x: Float32
    public var y: Float32
    public init(z: Float64, x: Float32, y: Float32) {
        this.z = z
        this.x = x
        this.y = y
    }
}

@C
struct S4F {
    public var a: Float32
    public var b: Float32
    public var c: Float32
    public var d: Float32
    public init(a: Float32, b: Float32, c: Float32, d: Float32) {
        this.a = a
        this.b = b
        this.c = c
        this.d = d
    }
}

@C
struct S2I {
    public var x: Float32
    public var y: Float32
    public var z: Int64
    public init(x: Float32, y: Float32, z: Int64) {
        this.x = x
        this.y = y
        this.z = z
    }
}

@C
struct SI2 {
    public var z: Int64
    public var x: Float32
    public var y: Float32
    public init(z: Int64, x: Float32, y: Float32) {
        this.z = z
        this.x = x
        this.y = y
    }
}

foreign func test_s2_s4(a0: S2, a1: S2, a2: S2, a3: S2, a4: S2, a5: S2, a6: S2, a7: S2, a8: S4): Int64
foreign func test_s3(i0: Int64, i1: Int64, i2: Int64, i3: Int64, i4: Int64, a0: S3, a1: S3): Int64
foreign func test_s2_9_d(a0: S2, a1: S2, a2: S2, a3: S2, a4: S2, a5: S2, a6: S2, a7: S2, a8: S2, d: Float64): Int64
foreign func test_s2_10(a0: S2, a1: S2, a2: S2, a3: S2, a4: S2, a5: S2, a6: S2, a7: S2, a8: S2, a9: S2): Int64
foreign func test_7f_s4_s2(f0: Float32, f1: Float32, f2: Float32, f3: Float32, f4: Float32, f5: Float32, f6: Float32, a0: S4, a1: S2): Int64
foreign func test_s4rev_s4f(i0: Int64, i1: Int64, i2: Int64, i3: Int64, i4: Int64, i5: Int64, a0: S4Rev, a1: S4F): Int64
foreign func test_mixed_s2i_si2(i0: Int64, i1: Int64, i2: Int64, i3: Int64, i4: Int64, a0: S2I, a1: SI2): Int64
foreign func c_ret_s2(x: Float32, y: Float32): S2
foreign func c_ret_s3(x: Float32, y: Float32, z: Float32): S3
foreign func c_ret_s4(x: Float32, y: Float32, z: Float64): S4
foreign func invoke_cj_callbacks(
    r2: CFunc<(Float32, Float32) -> S2>,
    r3: CFunc<(Float32, Float32, Float32) -> S3>,
    r4: CFunc<(Float32, Float32, Float64) -> S4>,
    f1: CFunc<(S2, S2, S2, S2, S2, S2, S2, S2, S4) -> Int64>,
    f2: CFunc<(Int64, Int64, Int64, Int64, Int64, S3, S3) -> Int64>,
    f3: CFunc<(S2, S2, S2, S2, S2, S2, S2, S2, S2, S2) -> Int64>
): Int64

@C func cj_ret_s2(x: Float32, y: Float32): S2 { S2(x, y) }
@C func cj_ret_s3(x: Float32, y: Float32, z: Float32): S3 { S3(x, y, z) }
@C func cj_ret_s4(x: Float32, y: Float32, z: Float64): S4 { S4(x, y, z) }
@C func cj_s2_s4(a0: S2, a1: S2, a2: S2, a3: S2, a4: S2, a5: S2, a6: S2, a7: S2, a8: S4): Int64 {
    Int64(a0.x + a1.x + a2.x + a3.x + a4.x + a5.x + a6.x + a7.x + a8.x + a8.y) + Int64(a8.z)
}
@C func cj_s3(i0: Int64, i1: Int64, i2: Int64, i3: Int64, i4: Int64, a0: S3, a1: S3): Int64 {
    i0 + i1 + i2 + i3 + i4 + Int64(a0.x + a0.y + a0.z + a1.x + a1.y + a1.z)
}
@C func cj_s2_10(a0: S2, a1: S2, a2: S2, a3: S2, a4: S2, a5: S2, a6: S2, a7: S2, a8: S2, a9: S2): Int64 {
    Int64(a0.x + a0.y + a1.x + a1.y + a2.x + a2.y + a3.x + a3.y + a4.x + a4.y +
          a5.x + a5.y + a6.x + a6.y + a7.x + a7.y + a8.x + a8.y + a9.x + a9.y)
}

main(): Int64 {
    unsafe {
        let r1 = test_s2_s4(
            S2(1.0, 0.0), S2(1.0, 0.0), S2(1.0, 0.0), S2(1.0, 0.0),
            S2(1.0, 0.0), S2(1.0, 0.0), S2(1.0, 0.0), S2(1.0, 0.0),
            S4(Float32(10), Float32(20), 30.0)
        )
        let r2 = test_s3(1, 1, 1, 1, 1, S3(10.0, 10.0, 10.0), S3(20.0, 20.0, 20.0))
        let r9d = test_s2_9_d(
            S2(1.0, 2.0), S2(3.0, 4.0), S2(5.0, 6.0), S2(7.0, 8.0),
            S2(9.0, 10.0), S2(11.0, 12.0), S2(13.0, 14.0), S2(15.0, 16.0),
            S2(17.0, 18.0), 100.0
        )
        let r10 = test_s2_10(
            S2(1.0, 2.0), S2(3.0, 4.0), S2(5.0, 6.0), S2(7.0, 8.0),
            S2(9.0, 10.0), S2(11.0, 12.0), S2(13.0, 14.0), S2(15.0, 16.0),
            S2(17.0, 18.0), S2(19.0, 20.0)
        )
        let r7f = test_7f_s4_s2(1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, S4(10.0, 20.0, 30.0), S2(40.0, 50.0))
        let rrev = test_s4rev_s4f(1, 2, 3, 4, 5, 6, S4Rev(10.0, 20.0, 30.0), S4F(40.0, 50.0, 60.0, 70.0))
        let rmix = test_mixed_s2i_si2(1, 2, 3, 4, 5, S2I(10.0, 20.0, 30), SI2(40, 50.0, 60.0))
        let cs2 = c_ret_s2(3.0, 4.0)
        let cs3 = c_ret_s3(5.0, 6.0, 7.0)
        let cs4 = c_ret_s4(8.0, 9.0, 10.0)
        let cb = invoke_cj_callbacks(cj_ret_s2, cj_ret_s3, cj_ret_s4, cj_s2_s4, cj_s3, cj_s2_10)

        println("s2_s4=${r1} s3=${r2}")
        println("r9d=${r9d} r10=${r10} r7f=${r7f} rrev=${rrev} rmix=${rmix}")
        println("ret=${Int64(cs2.x)},${Int64(cs2.y)}|${Int64(cs3.x)},${Int64(cs3.y)},${Int64(cs3.z)}|${Int64(cs4.x)},${Int64(cs4.y)},${Int64(cs4.z)} cb=${cb}")

        if (r1 != 68 || r2 != 95 || r9d != 271 || r10 != 210 || r7f != 178 || rrev != 301 || rmix != 225 ||
            cs2.x != 3.0 || cs2.y != 4.0 || cs3.x != 5.0 || cs3.y != 6.0 || cs3.z != 7.0 ||
            cs4.x != 8.0 || cs4.y != 9.0 || cs4.z != 10.0 || cb != 0) {
            return 1
        }
    }
    return 0
}
