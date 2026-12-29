// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// (Linux and x86) EXEC-PIPE-0: %frontendCompiler %dump-ir --dump-to-screen %f -o %n.%middle 2>&1 | compare %f
// (Linux and x86) ASSERT: scan declare i64 @c_take_si8(i64, i8)
// (Linux and x86) ASSERT: scan declare { i64, i8 } @c_ret_si8()
// (Linux and x86) ASSERT: scan declare i64 @c_take_sf32(double, float)
// (Linux and x86) ASSERT: scan declare { double, float } @c_ret_sf32()
// (Linux and x86) ASSERT: scan declare i64 @c_take_sf32_i8(double, i8)
// (Linux and x86) ASSERT: scan declare { double, i8 } @c_ret_sf32_i8()
// (Linux and x86) ASSERT: scan declare i64 @c_take_si8_f32(i64, float)
// (Linux and x86) ASSERT: scan declare { i64, float } @c_ret_si8_f32()
// (Linux and x86) ASSERT: scan declare i64 @c_take_sbool_bool(i64, i1 zeroext)
// (Linux and x86) ASSERT: scan declare i64 @c_take_si64_bool(i64, i1 zeroext)
// (Linux and x86) ASSERT: scan declare i64 @c_take_snest(i64, i8)
// (Linux and x86) ASSERT: scan declare i64 @c_take_ctrl_i8_i64(i8, i64)
// (Linux and x86) ASSERT: scan declare i64 @c_take_ctrl_f32_f64(float, double)
// (Linux and x86) ASSERT: scan declare i8 @c_ret_pad8_ir()
// (Linux and x86) ASSERT: scan declare i64 @c_take_mix_bool_ind(i1 zeroext, i64, %"record.default:SInd24"* byval(%"record.default:SInd24") align 8, i1 zeroext)
// (Linux and x86) ASSERT: scan define i64 @cjMixBoolInd(i1 zeroext %0, i64 %1, %"record.default:SInd24"* byval(%"record.default:SInd24") align 8 %2, i1 zeroext %3)
// (Linux and x86) ASSERT: regex-begin call i8 @c_ret_pad8_ir\(\)
// (Linux and x86) ASSERT: regex-after call void @llvm\.memcpy\.p0i8\.p0i8\.i64\(i8\* align 8 %[0-9]+, i8\* align 1 %cffi[0-9]*, i64 1, i1 false\)
// (Linux and x86) ASSERT: regex-begin define \{ i64, i8 \} @cjCb12b\(\)
// (Linux and x86) ASSERT: regex-after %ret\.copy = alloca \{ i64, i8 \}, align 8
// (Linux and x86) ASSERT: regex-after call void @llvm\.memcpy\.p0i8\.p0i8\.i64\(i8\* align 8 %[0-9]+, i8\* align 4 %[0-9]+, i64 12, i1 false\)
// (Linux and x86) ASSERT: regex-after load \{ i64, i8 \}, \{ i64, i8 \}\* %ret\.copy, align 8

@C
struct SI8 {
    public var a: Int8 = 0
    public var z: VArray<Int64, $0> = []
    public var b: Int8 = 0
}

@C
struct SF32 {
    public var a: Float32 = 0.0
    public var z: VArray<Float64, $0> = []
    public var b: Float32 = 0.0
}

@C
struct SF32I8 {
    public var a: Float32 = 0.0
    public var z: VArray<Int64, $0> = []
    public var b: Int8 = 0
}

@C
struct SI8F32 {
    public var a: Int8 = 0
    public var z: VArray<Float64, $0> = []
    public var b: Float32 = 0.0
}

@C
struct SBoolBool {
    public var a: Bool = false
    public var z: VArray<Int64, $0> = []
    public var b: Bool = false
}

@C
struct SI64Bool {
    public var a: Int64 = 0
    public var b: Bool = false
}

@C
struct SInnerI8 {
    public var x: Int8 = 0
    public var z: VArray<Int64, $0> = []
}

@C
struct SNest {
    public var a: SInnerI8 = SInnerI8()
    public var b: Int8 = 0
}

@C
struct SPad8 {
    public var a: Int8 = 0
    public var z: VArray<Int64, $0> = []
}

@C
struct S12B {
    public var a: Int32 = 0
    public var b: Int32 = 0
    public var c: Int8 = 0
}

@C
struct SBoolI64 {
    public var a: Bool = false
    public var b: Int64 = 0
}

@C
struct SInd24 {
    public var x: Int64 = 0
    public var y: Int64 = 0
    public var z: Int64 = 0
}

@C
struct CtrlI8I64 {
    public var a: Int8 = 0
    public var b: Int64 = 0
}

@C
struct CtrlF32F64 {
    public var a: Float32 = 0.0
    public var b: Float64 = 0.0
}

foreign func c_take_si8(s: SI8): Int64
foreign func c_ret_si8(): SI8
foreign func c_take_sf32(s: SF32): Int64
foreign func c_ret_sf32(): SF32
foreign func c_take_sf32_i8(s: SF32I8): Int64
foreign func c_ret_sf32_i8(): SF32I8
foreign func c_take_si8_f32(s: SI8F32): Int64
foreign func c_ret_si8_f32(): SI8F32
foreign func c_take_sbool_bool(s: SBoolBool): Int64
foreign func c_take_si64_bool(s: SI64Bool): Int64
foreign func c_take_snest(s: SNest): Int64
foreign func c_take_ctrl_i8_i64(s: CtrlI8I64): Int64
foreign func c_take_ctrl_f32_f64(s: CtrlF32F64): Int64
foreign func c_ret_pad8_ir(): SPad8
foreign func c_take_mix_bool_ind(a: SBoolI64, b: SInd24, c: Bool): Int64
foreign func c_call_cb_mix_bool_ind(fn: CFunc<(SBoolI64, SInd24, Bool) -> Int64>): Int64
foreign func c_call_cb_12b(ret: CFunc<() -> S12B>): Int64

@C
func cjCb12b(): S12B {
    return S12B()
}

@C
func cjMixBoolInd(a: SBoolI64, b: SInd24, c: Bool): Int64 {
    return if (a.a || c) { a.b + b.x } else { 0 }
}

main(): Int64 {
    unsafe {
        c_take_si8(SI8())
        c_ret_si8()
        c_take_sf32(SF32())
        c_ret_sf32()
        c_take_sf32_i8(SF32I8())
        c_ret_sf32_i8()
        c_take_si8_f32(SI8F32())
        c_ret_si8_f32()
        c_take_sbool_bool(SBoolBool())
        c_take_si64_bool(SI64Bool())
        c_take_snest(SNest())
        c_take_ctrl_i8_i64(CtrlI8I64())
        c_take_ctrl_f32_f64(CtrlF32F64())
        c_ret_pad8_ir()
        c_take_mix_bool_ind(SBoolI64(), SInd24(), true)
        c_call_cb_mix_bool_ind(cjMixBoolInd)
        c_call_cb_12b(cjCb12b)
    }
    return 0
}
