// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// (Linux and x86) EXEC-PIPE-0: %frontendCompiler %dump-ir --dump-to-screen %f -o %n.%middle 2>&1 | compare %f
// (Linux and x86) ASSERT: scan declare i64 @test_s2_s4(<2 x float>, <2 x float>, <2 x float>, <2 x float>, <2 x float>, <2 x float>, <2 x float>, <2 x float>, %"record.default:S4"* byval(%"record.default:S4") align 8)
// (Linux and x86) ASSERT: scan declare i64 @test_s3(i64, i64, i64, i64, i64, <2 x float>, float, <2 x float>, float)
// (Linux and x86) ASSERT: scan declare i64 @test_s2_10(<2 x float>, <2 x float>, <2 x float>, <2 x float>, <2 x float>, <2 x float>, <2 x float>, <2 x float>, %"record.default:S2"* byval(%"record.default:S2") align 8, %"record.default:S2"* byval(%"record.default:S2") align 8)
// (Linux and x86) ASSERT: scan declare i64 @test_7f_s4_s2(float, float, float, float, float, float, float, %"record.default:S4"* byval(%"record.default:S4") align 8, <2 x float>)
// (Linux and x86) ASSERT: scan declare i64 @test_s4rev_s4f(i64, i64, i64, i64, i64, i64, double, <2 x float>, <2 x float>, <2 x float>)
// (Linux and x86) ASSERT: scan declare i64 @test_mixed_s2i_si2(i64, i64, i64, i64, i64, <2 x float>, i64, %"record.default:SI2"* byval(%"record.default:SI2") align 8)

@C
struct S2 {
    public var x: Float32 = 0.0
    public var y: Float32 = 0.0
}

@C
struct S3 {
    public var x: Float32 = 0.0
    public var y: Float32 = 0.0
    public var z: Float32 = 0.0
}

@C
struct S4 {
    public var x: Float32 = 0.0
    public var y: Float32 = 0.0
    public var z: Float64 = 0.0
}

@C
struct S4Rev {
    public var z: Float64 = 0.0
    public var x: Float32 = 0.0
    public var y: Float32 = 0.0
}

@C
struct S4F {
    public var a: Float32 = 0.0
    public var b: Float32 = 0.0
    public var c: Float32 = 0.0
    public var d: Float32 = 0.0
}

@C
struct S2I {
    public var x: Float32 = 0.0
    public var y: Float32 = 0.0
    public var z: Int64 = 0
}

@C
struct SI2 {
    public var z: Int64 = 0
    public var x: Float32 = 0.0
    public var y: Float32 = 0.0
}

foreign func test_s2_s4(a0: S2, a1: S2, a2: S2, a3: S2, a4: S2, a5: S2, a6: S2, a7: S2, a8: S4): Int64
foreign func test_s3(i0: Int64, i1: Int64, i2: Int64, i3: Int64, i4: Int64, a0: S3, a1: S3): Int64
foreign func test_s2_10(a0: S2, a1: S2, a2: S2, a3: S2, a4: S2, a5: S2, a6: S2, a7: S2, a8: S2, a9: S2): Int64
foreign func test_7f_s4_s2(f0: Float32, f1: Float32, f2: Float32, f3: Float32, f4: Float32, f5: Float32, f6: Float32, a0: S4, a1: S2): Int64
foreign func test_s4rev_s4f(i0: Int64, i1: Int64, i2: Int64, i3: Int64, i4: Int64, i5: Int64, a0: S4Rev, a1: S4F): Int64
foreign func test_mixed_s2i_si2(i0: Int64, i1: Int64, i2: Int64, i3: Int64, i4: Int64, a0: S2I, a1: SI2): Int64

main(): Int64 {
    unsafe {
        let s2 = S2()
        let s3 = S3()
        let s4 = S4()
        let s4Rev = S4Rev()
        let s4F = S4F()
        let s2I = S2I()
        let sI2 = SI2()
        test_s2_s4(s2, s2, s2, s2, s2, s2, s2, s2, s4)
        test_s3(1, 2, 3, 4, 5, s3, s3)
        test_s2_10(s2, s2, s2, s2, s2, s2, s2, s2, s2, s2)
        test_7f_s4_s2(1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, s4, s2)
        test_s4rev_s4f(1, 2, 3, 4, 5, 6, s4Rev, s4F)
        test_mixed_s2i_si2(1, 2, 3, 4, 5, s2I, sI2)
    }
    return 0
}
