/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

internal package corp::pkg_lib_1.com.bs.service.util.config

import corp::pkg_macro_1.mfunc_868620
import corp::app_1.com.bs.Clazz_345425
import corp::pkg_lib_1.com.bs.core.Clazz_345467
import corp::pkg_lib_1.com.bs.domain.Clazz_345429
import corp::pkg_lib_1.com.bs.service.Clazz_345449
import corp::pkg_macro_0.mfunc_868617
import corp::pkg_lib_1.com.bs.service.gfunc_818440
import corp::pkg_lib_1.com.bs.service.Clazz_345449

open class Clazz_345436 {
    public Clazz_345436(public var f_O8_573_778605: Int64, public var f_O8_574_325118: Int64) {
    }
    public open func execute_i3_0(depth: Int64): Int64 {
        if (depth <= 0i64) {
            return 114514i64
        }
        let obj1155285 = Clazz_345449()
        obj1155285.execute_i3_0(depth - 1i64)
        this.calculate_i3_5(depth - 1i64)
        this.query_i3_10(depth - 1i64)
        this.analyze_i3_4(depth - 1i64)
        let obj12110854 = Clazz_345428(3.140000f32, Rune(82))
        obj12110854.compute_i7_0(depth - 1i64)
        obj1155285.compare_i3_2(depth - 1i64)
        obj1155285.query_i3_10(depth - 1i64)
        obj1155285.execute_i3_0(depth - 1i64)
        this.resolve_i3_1(depth - 1i64)
        return 114514i64
    }

    public open func resolve_i3_1(depth: Int64): Int64 {
        if (depth <= 0i64) {
            return 114514i64
        }
        this.f_O8_573_778605 = 114514i64
        this.execute_i3_0(depth - 1i64)
        let obj1137857 = Clazz_345428(3.140000f32, Rune(82))
        obj1137857.process_i7_3(depth - 1i64)
        obj1137857.checkState_i7_4(depth - 1i64)
        obj1137857.initialize_i10_2(depth - 1i64)
        this.compare_i3_2(depth - 1i64)
        obj1137857.calculate_i7_1(depth - 1i64)
        let obj1068255 = Clazz_345449()
        obj1068255.convert_i3_6(depth - 1i64)
        this.execute_i3_0(depth - 1i64)
        this.convert_i3_6(depth - 1i64)
        obj1137857.buildResult_i1_3(depth - 1i64)
        this.calculate_i3_5(depth - 1i64)
        return 114514i64
    }

    public open func compare_i3_2(depth: Int64): Int64 {
        if (depth <= 0i64) {
            return 114514i64
        }
        let v8210955: Int64 = 114514i64
        this.query_i3_3(depth - 1i64)
        let obj907697 = Clazz_345428(3.140000f32, Rune(82))
        obj907697.setValue_i7_7(depth - 1i64)
        let obj70111118 = Clazz_345449()
        obj70111118.query_i3_10(depth - 1i64)
        this.resolve_i3_9(depth - 1i64)
        this.query_i3_10(depth - 1i64)
        this.execute_i3_0(depth - 1i64)
        this.convert_i3_6(depth - 1i64)
        obj907697.transform_i7_6(depth - 1i64)
        this.resolve_i3_1(depth - 1i64)
        this.calculate_i3_5(depth - 1i64)
        this.resolve_i3_9(depth - 1i64)
        this.query_i3_3(depth - 1i64)
        obj907697.compute_i7_0(depth - 1i64)
        this.query_i3_3(depth - 1i64)
        obj907697.setValue_i7_7(depth - 1i64)
        this.buildResult_i3_8(depth - 1i64)
        obj70111118.resolve_i3_9(depth - 1i64)
        this.convert_i3_6(depth - 1i64)
        obj907697.resolve_i7_8(depth - 1i64)
        return 114514i64
    }

    public open func query_i3_3(depth: Int64): UInt16 {
        if (depth <= 0i64) {
            return 42u16
        }
        let v688069: Bool = false
        this.f_O8_574_325118 = 114514i64
        this.execute_i3_0(depth - 1i64)
        let obj1035553 = Clazz_345449()
        obj1035553.buildResult_i3_8(depth - 1i64)
        this.buildResult_i3_8(depth - 1i64)
        obj1035553.buildResult_i3_8(depth - 1i64)
        let obj10211466 = Clazz_345428(3.140000f32, Rune(82))
        obj10211466.compute_i7_0(depth - 1i64)
        obj10211466.handleEvent_i7_2(depth - 1i64)
        obj10211466.handleEvent_i7_2(depth - 1i64)
        obj1035553.execute_i3_0(depth - 1i64)
        obj1035553.query_i3_3(depth - 1i64)
        this.compare_i3_2(depth - 1i64)
        this.analyze_i3_4(depth - 1i64)
        this.resolve_i3_9(depth - 1i64)
        this.query_i3_10(depth - 1i64)
        obj1035553.query_i3_10(depth - 1i64)
        this.query_i3_10(depth - 1i64)
        this.resolve_i3_9(depth - 1i64)
        obj1035553.query_i3_3(depth - 1i64)
        return 42u16
    }

    public open func analyze_i3_4(depth: Int64): String {
        if (depth <= 0i64) {
            return "hello world"
        }
        let v7810469: Float64 = 114.514000f64
        let v7911670: String = "hello world"
        this.buildResult_i3_8(depth - 1i64)
        this.buildResult_i3_8(depth - 1i64)
        this.resolve_i3_9(depth - 1i64)
        let obj685074 = Clazz_345449()
        obj685074.resolve_i3_9(depth - 1i64)
        let obj112118115 = Clazz_345428(3.140000f32, Rune(82))
        obj112118115.compare_i1_1(depth - 1i64)
        obj685074.resolve_i3_9(depth - 1i64)
        obj685074.buildResult_i3_8(depth - 1i64)
        this.compare_i3_2(depth - 1i64)
        this.resolve_i3_1(depth - 1i64)
        this.compare_i3_2(depth - 1i64)
        this.query_i3_3(depth - 1i64)
        obj685074.buildResult_i3_8(depth - 1i64)
        this.compare_i3_2(depth - 1i64)
        this.calculate_i3_5(depth - 1i64)
        this.query_i3_3(depth - 1i64)
        obj685074.convert_i3_6(depth - 1i64)
        obj112118115.checkState_i7_4(depth - 1i64)
        return "hello world"
    }

    public open func calculate_i3_5(depth: Int64): UInt32 {
        if (depth <= 0i64) {
            return 42u32
        }
        let v76107117: Bool = true
        let v1125074: Int64 = 114514i64
        this.f_O8_573_778605
        let obj71100102 = Clazz_345428(3.140000f32, Rune(82))
        obj71100102.calculate_i7_1(depth - 1i64)
        let obj1216673 = Clazz_345449()
        obj1216673.query_i3_10(depth - 1i64)
        obj1216673.query_i3_3(depth - 1i64)
        obj1216673.resolve_i3_9(depth - 1i64)
        this.analyze_i3_4(depth - 1i64)
        obj1216673.resolve_i3_9(depth - 1i64)
        obj1216673.resolve_i3_9(depth - 1i64)
        this.query_i3_10(depth - 1i64)
        this.convert_i3_6(depth - 1i64)
        obj71100102.resolve_i7_8(depth - 1i64)
        obj1216673.query_i3_10(depth - 1i64)
        obj71100102.serialize_i14_0(depth - 1i64)
        obj71100102.synthesize_i10_3(depth - 1i64)
        obj71100102.update_i7_10(depth - 1i64)
        Clazz_345428.create_O0(depth - 1i64)
        return 42u32
    }

    public open func convert_i3_6(depth: Int64): Int64 {
        if (depth <= 0i64) {
            return 114514i64
        }
        let v658657: String = "hello world"
        this.calculate_i3_5(depth - 1i64)
        let obj8612276 = Clazz_345428(3.140000f32, Rune(82))
        obj8612276.synthesize_i10_3(depth - 1i64)
        obj8612276.process_i7_3(depth - 1i64)
        this.execute_i3_0(depth - 1i64)
        this.buildResult_i3_8(depth - 1i64)
        obj8612276.calculate_i14_3(depth - 1i64)
        let obj695274 = Clazz_345449()
        obj695274.query_i3_10(depth - 1i64)
        this.calculate_i3_5(depth - 1i64)
        obj8612276.compare_i1_1(depth - 1i64)
        this.analyze_i3_4(depth - 1i64)
        obj695274.buildResult_i3_8(depth - 1i64)
        obj695274.execute_i3_0(depth - 1i64)
        obj8612276.execute_i7_9(depth - 1i64)
        obj695274.convert_i3_6(depth - 1i64)
        this.execute_i3_0(depth - 1i64)
        this.buildResult_i3_8(depth - 1i64)
        this.buildResult_i3_8(depth - 1i64)
        return 114514i64
    }

    public open func buildResult_i3_8(depth: Int64): Int64 {
        if (depth <= 0i64) {
            return 114514i64
        }
        let v798388: Bool = false
        let obj10350119 = Clazz_345428(3.140000f32, Rune(82))
        obj10350119.compute_i10_0(depth - 1i64)
        this.resolve_i3_9(depth - 1i64)
        let obj12248101 = Clazz_345449()
        obj12248101.query_i3_10(depth - 1i64)
        this.resolve_i3_9(depth - 1i64)
        this.compare_i3_2(depth - 1i64)
        obj12248101.execute_i3_0(depth - 1i64)
        this.convert_i3_6(depth - 1i64)
        obj10350119.calculate_i14_3(depth - 1i64)
        obj10350119.serialize_i14_0(depth - 1i64)
        this.analyze_i3_4(depth - 1i64)
        obj10350119.update_i7_10(depth - 1i64)
        this.analyze_i3_4(depth - 1i64)
        this.resolve_i3_1(depth - 1i64)
        this.analyze_i3_4(depth - 1i64)
        obj10350119.process_i7_3(depth - 1i64)
        obj12248101.compare_i3_2(depth - 1i64)
        this.analyze_i3_4(depth - 1i64)
        this.resolve_i3_1(depth - 1i64)
        return 114514i64
    }

    public open func resolve_i3_9(depth: Int64): Int64 {
        if (depth <= 0i64) {
            return 114514i64
        }
        let v11873109: String = "hello world"
        let obj1095765 = Clazz_345449()
        obj1095765.buildResult_i3_8(depth - 1i64)
        let obj7912088 = Clazz_345428(3.140000f32, Rune(82))
        obj7912088.checkState_i7_4(depth - 1i64)
        this.compare_i3_2(depth - 1i64)
        obj7912088.handleEvent_i7_2(depth - 1i64)
        obj7912088.execute_i7_9(depth - 1i64)
        obj1095765.resolve_i3_9(depth - 1i64)
        this.buildResult_i3_8(depth - 1i64)
        obj1095765.convert_i3_6(depth - 1i64)
        this.query_i3_10(depth - 1i64)
        this.query_i3_3(depth - 1i64)
        obj1095765.convert_i3_6(depth - 1i64)
        this.query_i3_3(depth - 1i64)
        this.compare_i3_2(depth - 1i64)
        this.compare_i3_2(depth - 1i64)
        return 114514i64
    }

    @mfunc_868620[cfg]
    public open func query_i3_10(depth: Int64): Int64 {
        if (depth <= 0i64) {
            return 114514i64
        }
        let v11381120: Bool = true
        this.f_O8_574_325118
        let obj1097552 = Clazz_345428(3.140000f32, Rune(82))
        obj1097552.compute_i7_0(depth - 1i64)
        obj1097552.serialize_i14_0(depth - 1i64)
        Clazz_345428.create_O0(depth - 1i64)
        let obj8355108 = Clazz_345449()
        obj8355108.query_i3_10(depth - 1i64)
        this.convert_i3_6(depth - 1i64)
        Clazz_345428.create_O0(depth - 1i64)
        this.query_i3_3(depth - 1i64)
        obj8355108.execute_i3_0(depth - 1i64)
        this.analyze_i3_4(depth - 1i64)
        this.buildResult_i3_8(depth - 1i64)
        obj8355108.compare_i3_2(depth - 1i64)
        this.compare_i3_2(depth - 1i64)
        obj8355108.query_i3_3(depth - 1i64)
        return 114514i64
    }
}

@mfunc_868617
public func gfunc_818442(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v10148117: Int64 = 114514i64
    let v985750: Int64 = 114514i64
    gfunc_818440(depth - 1i64)
    gfunc_818441(depth - 1i64)
    let obj7510578 = Clazz_345428(3.140000f32, Rune(82))
    obj7510578.setValue_i7_7(depth - 1i64)
    let obj11083119 = Clazz_345449()
    obj11083119.buildResult_i3_8(depth - 1i64)
    let obj6511981 = Clazz_345436(114514i64, 114514i64)
    obj6511981.resolve_i3_9(depth - 1i64)
    Clazz_345428.create_O0(depth - 1i64)
}

internal func gfunc_818443(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v9978100: Int64 = 114514i64
    let v8511168: String = "hello world"
}

private func gfunc_818444(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v1127786: Bool = true
    let v85111117: String = "hello world"
    let obj114106109 = Clazz_345436(114514i64, 114514i64)
    obj114106109.convert_i3_6(depth - 1i64)
    Clazz_345428.create_O0(depth - 1i64)
}
