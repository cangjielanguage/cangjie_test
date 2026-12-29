// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// (x86) DEPENDENCE: %n.c
// (x86) EXEC: %clang %clang_shared_opt %n.c -o %cffi_output
// (x86) EXEC: %compiler %cmp_opt %cffi-link %f -o %output
// (x86) EXEC-PIPE: %pwd_to_ld_path %run %run_opt %output %run_args 2>&1 | compare %f
// (x86) EXEC: %compiler %cmp_opt %enableO2 %cffi-link %f -o %output
// (x86) EXEC-PIPE: %pwd_to_ld_path %run %run_opt %output %run_args 2>&1 | compare %f
// (x86) ASSERT: scan core si8=-12953 ret=-25,9 cb=0 sf32=6019 ret=-19,6 cb=0
// (x86) ASSERT: scan mixed sf32i8=14021 si8f32=11009 si16=-123394322 si32=-123455921090 sbool=10,1 snest=-20957 cb=0
// (x86) ASSERT: scan hardening pad8=-19 mix=1112341 cb12b=0 cbmix=0
// (x86) ASSERT: scan controls i8i64=-28487 f32f64=-6975 i8f64=-10966 cb=0

@C
struct SI8 {
    public var a: Int8
    public var z: VArray<Int64, $0> = []
    public var b: Int8
    public init(a: Int8, b: Int8) {
        this.a = a
        this.b = b
    }
}

@C
struct SF32 {
    public var a: Float32
    public var z: VArray<Float64, $0> = []
    public var b: Float32
    public init(a: Float32, b: Float32) {
        this.a = a
        this.b = b
    }
}

@C
struct SF32I8 {
    public var a: Float32
    public var z: VArray<Int64, $0> = []
    public var b: Int8
    public init(a: Float32, b: Int8) {
        this.a = a
        this.b = b
    }
}

@C
struct SI8F32 {
    public var a: Int8
    public var z: VArray<Float64, $0> = []
    public var b: Float32
    public init(a: Int8, b: Float32) {
        this.a = a
        this.b = b
    }
}

@C
struct SI16I16 {
    public var a: Int16
    public var z: VArray<Int64, $0> = []
    public var b: Int16
    public init(a: Int16, b: Int16) {
        this.a = a
        this.b = b
    }
}

@C
struct SI32I32 {
    public var a: Int32
    public var z: VArray<Int64, $0> = []
    public var b: Int32
    public init(a: Int32, b: Int32) {
        this.a = a
        this.b = b
    }
}

@C
struct SBoolBool {
    public var a: Bool
    public var z: VArray<Int64, $0> = []
    public var b: Bool
    public init(a: Bool, b: Bool) {
        this.a = a
        this.b = b
    }
}

@C
struct SInnerI8 {
    public var x: Int8
    public var z: VArray<Int64, $0> = []
    public init(x: Int8) {
        this.x = x
    }
}

@C
struct SNest {
    public var a: SInnerI8
    public var b: Int8
    public init(a: SInnerI8, b: Int8) {
        this.a = a
        this.b = b
    }
}

@C
struct SPad8 {
    public var a: Int8 = 0
    public var z: VArray<Int64, $0> = []
}

@C
struct S12B {
    public var a: Int32
    public var b: Int32
    public var c: Int8
    public init(a: Int32, b: Int32, c: Int8) {
        this.a = a
        this.b = b
        this.c = c
    }
}

@C
struct SBoolI64 {
    public var a: Bool
    public var b: Int64
    public init(a: Bool, b: Int64) {
        this.a = a
        this.b = b
    }
}

@C
struct SInd24 {
    public var x: Int64
    public var y: Int64
    public var z: Int64
    public init(x: Int64, y: Int64, z: Int64) {
        this.x = x
        this.y = y
        this.z = z
    }
}

@C
struct CtrlI8I64 {
    public var a: Int8
    public var b: Int64
    public init(a: Int8, b: Int64) {
        this.a = a
        this.b = b
    }
}

@C
struct CtrlF32F64 {
    public var a: Float32
    public var b: Float64
    public init(a: Float32, b: Float64) {
        this.a = a
        this.b = b
    }
}

@C
struct CtrlI8F64 {
    public var a: Int8
    public var z: VArray<Int64, $0> = []
    public var b: Float64
    public init(a: Int8, b: Float64) {
        this.a = a
        this.b = b
    }
}

foreign func c_take_si8(s: SI8): Int64
foreign func c_ret_si8(a: Int8, b: Int8): SI8
foreign func c_call_cb_si8(take: CFunc<(SI8) -> Int64>, ret: CFunc<(Int8, Int8) -> SI8>): Int64

foreign func c_take_sf32(s: SF32): Int64
foreign func c_ret_sf32(a: Float32, b: Float32): SF32
foreign func c_call_cb_sf32(take: CFunc<(SF32) -> Int64>, ret: CFunc<(Float32, Float32) -> SF32>): Int64

foreign func c_take_sf32_i8(s: SF32I8): Int64
foreign func c_ret_sf32_i8(a: Float32, b: Int8): SF32I8
foreign func c_call_cb_sf32_i8(take: CFunc<(SF32I8) -> Int64>, ret: CFunc<(Float32, Int8) -> SF32I8>): Int64

foreign func c_take_si8_f32(s: SI8F32): Int64
foreign func c_ret_si8_f32(a: Int8, b: Float32): SI8F32
foreign func c_call_cb_si8_f32(take: CFunc<(SI8F32) -> Int64>, ret: CFunc<(Int8, Float32) -> SI8F32>): Int64

foreign func c_take_si16_i16(s: SI16I16): Int64
foreign func c_ret_si16_i16(a: Int16, b: Int16): SI16I16
foreign func c_call_cb_si16_i16(take: CFunc<(SI16I16) -> Int64>, ret: CFunc<(Int16, Int16) -> SI16I16>): Int64

foreign func c_take_si32_i32(s: SI32I32): Int64
foreign func c_ret_si32_i32(a: Int32, b: Int32): SI32I32
foreign func c_call_cb_si32_i32(take: CFunc<(SI32I32) -> Int64>, ret: CFunc<(Int32, Int32) -> SI32I32>): Int64

foreign func c_take_sbool_bool(s: SBoolBool): Int64
foreign func c_ret_sbool_bool(a: Bool, b: Bool): SBoolBool
foreign func c_call_cb_sbool_bool(take: CFunc<(SBoolBool) -> Int64>, ret: CFunc<(Bool, Bool) -> SBoolBool>): Int64

foreign func c_take_snest(s: SNest): Int64
foreign func c_ret_snest(x: Int8, b: Int8): SNest
foreign func c_call_cb_snest(take: CFunc<(SNest) -> Int64>, ret: CFunc<(Int8, Int8) -> SNest>): Int64

foreign func c_ret_pad8(): SPad8
foreign func c_call_cb_12b(ret: CFunc<(Int32, Int32, Int8) -> S12B>): Int64

foreign func c_take_mix_bool_ind(a: SBoolI64, b: SInd24, c: Bool): Int64
foreign func c_call_cb_mix_bool_ind(fn: CFunc<(SBoolI64, SInd24, Bool) -> Int64>): Int64

foreign func c_take_ctrl_i8_i64(s: CtrlI8I64): Int64
foreign func c_ret_ctrl_i8_i64(a: Int8, b: Int64): CtrlI8I64
foreign func c_call_cb_ctrl_i8_i64(
    take: CFunc<(CtrlI8I64) -> Int64>,
    ret: CFunc<(Int8, Int64) -> CtrlI8I64>
): Int64

foreign func c_take_ctrl_f32_f64(s: CtrlF32F64): Int64
foreign func c_ret_ctrl_f32_f64(a: Float32, b: Float64): CtrlF32F64
foreign func c_call_cb_ctrl_f32_f64(
    take: CFunc<(CtrlF32F64) -> Int64>,
    ret: CFunc<(Float32, Float64) -> CtrlF32F64>
): Int64

foreign func c_take_ctrl_i8_f64(s: CtrlI8F64): Int64
foreign func c_ret_ctrl_i8_f64(a: Int8, b: Float64): CtrlI8F64
foreign func c_call_cb_ctrl_i8_f64(
    take: CFunc<(CtrlI8F64) -> Int64>,
    ret: CFunc<(Int8, Float64) -> CtrlI8F64>
): Int64

@C
func cjTakeSI8(s: SI8): Int64 {
    return Int64(s.a) * 1000 + Int64(s.b)
}

@C
func cjRetSI8(a: Int8, b: Int8): SI8 {
    return SI8(a, b)
}

@C
func cjTakeSF32(s: SF32): Int64 {
    return Int64(s.a * 4.0) * 1000 + Int64(s.b * 4.0)
}

@C
func cjRetSF32(a: Float32, b: Float32): SF32 {
    return SF32(a, b)
}

@C
func cjTakeSF32I8(s: SF32I8): Int64 {
    return Int64(s.a * 4.0) * 1000 + Int64(s.b)
}

@C
func cjRetSF32I8(a: Float32, b: Int8): SF32I8 {
    return SF32I8(a, b)
}

@C
func cjTakeSI8F32(s: SI8F32): Int64 {
    return Int64(s.a) * 1000 + Int64(s.b * 4.0)
}

@C
func cjRetSI8F32(a: Int8, b: Float32): SI8F32 {
    return SI8F32(a, b)
}

@C
func cjTakeSI16I16(s: SI16I16): Int64 {
    return Int64(s.a) * 100000 + Int64(s.b)
}

@C
func cjRetSI16I16(a: Int16, b: Int16): SI16I16 {
    return SI16I16(a, b)
}

@C
func cjTakeSI32I32(s: SI32I32): Int64 {
    return Int64(s.a) * 1000000 + Int64(s.b)
}

@C
func cjRetSI32I32(a: Int32, b: Int32): SI32I32 {
    return SI32I32(a, b)
}

@C
func cjTakeSBoolBool(s: SBoolBool): Int64 {
    let hi = if (s.a) { 10 } else { 0 }
    let lo = if (s.b) { 1 } else { 0 }
    return hi + lo
}

@C
func cjRetSBoolBool(a: Bool, b: Bool): SBoolBool {
    return SBoolBool(a, b)
}

@C
func cjTakeSNest(s: SNest): Int64 {
    return Int64(s.a.x) * 1000 + Int64(s.b)
}

@C
func cjRetSNest(x: Int8, b: Int8): SNest {
    return SNest(SInnerI8(x), b)
}

@C
func cjRet12B(a: Int32, b: Int32, c: Int8): S12B {
    return S12B(a, b, c)
}

@C
func cjMixBoolInd(a: SBoolI64, b: SInd24, c: Bool): Int64 {
    let aVal = if (a.a) { 1000000 } else { 0 }
    let cVal = if (c) { 1 } else { 0 }
    return aVal + a.b * 10000 + b.x * 1000 + b.y * 100 + b.z * 10 + cVal
}

@C
func cjTakeCtrlI8I64(s: CtrlI8I64): Int64 {
    return Int64(s.a) * 1000 + s.b
}

@C
func cjRetCtrlI8I64(a: Int8, b: Int64): CtrlI8I64 {
    return CtrlI8I64(a, b)
}

@C
func cjTakeCtrlF32F64(s: CtrlF32F64): Int64 {
    return Int64(s.a * 4.0) * 1000 + Int64(s.b * 4.0)
}

@C
func cjRetCtrlF32F64(a: Float32, b: Float64): CtrlF32F64 {
    return CtrlF32F64(a, b)
}

@C
func cjTakeCtrlI8F64(s: CtrlI8F64): Int64 {
    return Int64(s.a) * 1000 + Int64(s.b * 4.0)
}

@C
func cjRetCtrlI8F64(a: Int8, b: Float64): CtrlI8F64 {
    return CtrlI8F64(a, b)
}

func checkCore(): Int64 {
    unsafe {
        let si8Val = c_take_si8(SI8(-13, 47))
        let si8Ret = c_ret_si8(-25, 9)
        let si8Cb = c_call_cb_si8(cjTakeSI8, cjRetSI8)

        let sf32Val = c_take_sf32(SF32(1.5, 4.75))
        let sf32Ret = c_ret_sf32(-4.75, 1.5)
        let sf32Cb = c_call_cb_sf32(cjTakeSF32, cjRetSF32)

        let sf32RetA = Int64(sf32Ret.a * 4.0)
        let sf32RetB = Int64(sf32Ret.b * 4.0)
        println(
            "core si8=${si8Val} ret=${si8Ret.a},${si8Ret.b} cb=${si8Cb} " +
            "sf32=${sf32Val} ret=${sf32RetA},${sf32RetB} cb=${sf32Cb}"
        )

        if (si8Val != -12953 || si8Ret.a != -25 || si8Ret.b != 9 || si8Cb != 0) {
            return 1
        }
        if (sf32Val != 6019 || !(sf32Ret.a >= -4.75 && sf32Ret.a <= -4.75)) {
            return 1
        }
        if (!(sf32Ret.b >= 1.5 && sf32Ret.b <= 1.5) || sf32Cb != 0) {
            return 1
        }
    }
    return 0
}

func checkMixedIntAndFloat(): (Int64, Int64, Int64) {
    unsafe {
        let f32i8Val = c_take_sf32_i8(SF32I8(3.5, 21))
        let f32i8Ret = c_ret_sf32_i8(-2.25, 17)
        let f32i8Cb = c_call_cb_sf32_i8(cjTakeSF32I8, cjRetSF32I8)

        let i8f32Val = c_take_si8_f32(SI8F32(11, 2.25))
        let i8f32Ret = c_ret_si8_f32(-7, 3.5)
        let i8f32Cb = c_call_cb_si8_f32(cjTakeSI8F32, cjRetSI8F32)

        if (f32i8Val != 14021 || !(f32i8Ret.a >= -2.25 && f32i8Ret.a <= -2.25) || f32i8Ret.b != 17) {
            return (-1, -1, 1)
        }
        if (i8f32Val != 11009 || i8f32Ret.a != -7 || !(i8f32Ret.b >= 3.5 && i8f32Ret.b <= 3.5)) {
            return (-1, -1, 1)
        }
        return (f32i8Val, i8f32Val, f32i8Cb + i8f32Cb)
    }
}

func checkMixedPadded(): Int64 {
    unsafe {
        let (f32i8Val, i8f32Val, mixedCb) = checkMixedIntAndFloat()
        let i16Val = c_take_si16_i16(SI16I16(-1234, 5678))
        let i16Ret = c_ret_si16_i16(321, -654)
        let i16Cb = c_call_cb_si16_i16(cjTakeSI16I16, cjRetSI16I16)

        let i32Val = c_take_si32_i32(SI32I32(-123456, 78910))
        let i32Ret = c_ret_si32_i32(65432, -12345)
        let i32Cb = c_call_cb_si32_i32(cjTakeSI32I32, cjRetSI32I32)

        let boolA = c_take_sbool_bool(SBoolBool(true, false))
        let boolB = c_take_sbool_bool(SBoolBool(false, true))
        let boolRet = c_ret_sbool_bool(false, true)
        let boolCb = c_call_cb_sbool_bool(cjTakeSBoolBool, cjRetSBoolBool)

        let nestVal = c_take_snest(SNest(SInnerI8(-21), 43))
        let nestRet = c_ret_snest(12, -34)
        let nestCb = c_call_cb_snest(cjTakeSNest, cjRetSNest)

        let cbSum = mixedCb + i16Cb + i32Cb + boolCb + nestCb
        println(
            "mixed sf32i8=${f32i8Val} si8f32=${i8f32Val} si16=${i16Val} si32=${i32Val} " +
            "sbool=${boolA},${boolB} snest=${nestVal} cb=${cbSum}"
        )

        if (i16Val != -123394322 || i16Ret.a != 321 || i16Ret.b != -654) {
            return 1
        }
        if (i32Val != -123455921090 || i32Ret.a != 65432 || i32Ret.b != -12345) {
            return 1
        }
        if (boolA != 10 || boolB != 1 || boolRet.a || !boolRet.b) {
            return 1
        }
        if (nestVal != -20957 || nestRet.a.x != 12 || nestRet.b != -34 || cbSum != 0) {
            return 1
        }
    }
    return 0
}

func checkHardening(): Int64 {
    unsafe {
        let pad8 = c_ret_pad8()
        let mixVal = c_take_mix_bool_ind(SBoolI64(true, 11), SInd24(2, 3, 4), true)
        let cb12b = c_call_cb_12b(cjRet12B)
        let cbMix = c_call_cb_mix_bool_ind(cjMixBoolInd)

        println("hardening pad8=${pad8.a} mix=${mixVal} cb12b=${cb12b} cbmix=${cbMix}")

        if (pad8.a != -19 || mixVal != 1112341 || cb12b != 0 || cbMix != 0) {
            return 1
        }
    }
    return 0
}

func checkControls(): Int64 {
    unsafe {
        let i8i64Val = c_take_ctrl_i8_i64(CtrlI8I64(-29, 513))
        let i8i64Ret = c_ret_ctrl_i8_i64(13, -777)
        let i8i64Cb = c_call_cb_ctrl_i8_i64(cjTakeCtrlI8I64, cjRetCtrlI8I64)

        let f32f64Val = c_take_ctrl_f32_f64(CtrlF32F64(-1.75, 6.25))
        let f32f64Ret = c_ret_ctrl_f32_f64(2.5, -7.75)
        let f32f64Cb = c_call_cb_ctrl_f32_f64(cjTakeCtrlF32F64, cjRetCtrlF32F64)

        let i8f64Val = c_take_ctrl_i8_f64(CtrlI8F64(-11, 8.5))
        let i8f64Ret = c_ret_ctrl_i8_f64(23, -9.25)
        let i8f64Cb = c_call_cb_ctrl_i8_f64(cjTakeCtrlI8F64, cjRetCtrlI8F64)

        let cbSum = i8i64Cb + f32f64Cb + i8f64Cb
        println("controls i8i64=${i8i64Val} f32f64=${f32f64Val} i8f64=${i8f64Val} cb=${cbSum}")

        if (i8i64Val != -28487 || i8i64Ret.a != 13 || i8i64Ret.b != -777) {
            return 1
        }
        if (f32f64Val != -6975 || !(f32f64Ret.a >= 2.5 && f32f64Ret.a <= 2.5)) {
            return 1
        }
        if (!(f32f64Ret.b >= -7.75 && f32f64Ret.b <= -7.75)) {
            return 1
        }
        if (i8f64Val != -10966 || i8f64Ret.a != 23) {
            return 1
        }
        if (!(i8f64Ret.b >= -9.25 && i8f64Ret.b <= -9.25) || cbSum != 0) {
            return 1
        }
    }
    return 0
}

main(): Int64 {
    if (checkCore() != 0) {
        return 1
    }
    if (checkMixedPadded() != 0) {
        return 1
    }
    if (checkHardening() != 0) {
        return 1
    }
    if (checkControls() != 0) {
        return 1
    }
    return 0
}
