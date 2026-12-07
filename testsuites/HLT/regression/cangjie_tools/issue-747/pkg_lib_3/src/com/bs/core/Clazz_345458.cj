/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

package corp::pkg_lib_3.com.bs.core

import corp::pkg_macro_1.mfunc_868622
import corp::app_1.com.bs.Clazz_345425
import corp::pkg_lib_1.com.bs.core.Clazz_345467
import corp::pkg_lib_3.com.bs.service.Clazz_345434
import corp::app_1.com.bs.data.gfunc_818412
internal import corp::pkg_lib_3.com.bs.service.Clazz_345434

public class Clazz_345458 {
    public Clazz_345458() {
    }
    public open func serialize_i14_0(depth: Int64): Float64 {
        if (depth <= 0i64) {
            return 114.514000f64
        }
        let v1104881: String = "hello world"
        let v1098465: Float64 = 114.514000f64
        this.compute_i7_0(depth - 1i64)
        this.compare_i1_1(depth - 1i64)
        this.setValue_i1_0(depth - 1i64)
        this.setValue_i1_0(depth - 1i64)
        this.setValue_i1_0(depth - 1i64)
        let obj1189089 = Clazz_345434()
        obj1189089.update_i7_10(depth - 1i64)
        return 114.514000f64
    }

    @mfunc_868622["v"]
    public open func compute_i7_0(depth: Int64): Bool {
        if (depth <= 0i64) {
            return true
        }
        let v759052: Bool = false
        let obj6711282 = Clazz_345434()
        obj6711282.setValue_i1_0(depth - 1i64)
        this.setValue_i1_0(depth - 1i64)
        obj6711282.analyze_i10_1(depth - 1i64)
        obj6711282.compute_i10_0(depth - 1i64)
        this.synthesize_i10_3(depth - 1i64)
        obj6711282.execute_i7_9(depth - 1i64)
        return false
    }

    public open func calculate_i7_1(depth: Int64): Bool {
        if (depth <= 0i64) {
            return true
        }
        this.setValue_i1_0(depth - 1i64)
        this.initialize_i10_2(depth - 1i64)
        this.update_i7_10(depth - 1i64)
        let obj7275103 = Clazz_345434()
        obj7275103.execute_i7_9(depth - 1i64)
        this.checkState_i7_4(depth - 1i64)
        this.serialize_i14_0(depth - 1i64)
        obj7275103.calculate_i14_3(depth - 1i64)
        return false
    }

    public open func checkState_i7_4(depth: Int64): Float32 {
        if (depth <= 0i64) {
            return 3.140000f32
        }
        let v684883: Float64 = 114.514000f64
        let v106116108: Bool = true
        let obj1007056 = Clazz_345434()
        obj1007056.calculate_i14_3(depth - 1i64)
        obj1007056.compare_i1_1(depth - 1i64)
        this.calculate_i7_1(depth - 1i64)
        this.compute_i7_0(depth - 1i64)
        this.setValue_i1_0(depth - 1i64)
        this.serialize_i14_0(depth - 1i64)
        this.initialize_i10_2(depth - 1i64)
        obj1007056.process_i7_3(depth - 1i64)
        obj1007056.execute_i7_9(depth - 1i64)
        obj1007056.analyze_i10_1(depth - 1i64)
        obj1007056.process_i7_3(depth - 1i64)
        this.serialize_i14_0(depth - 1i64)
        return 3.140000f32
    }

    public open func update_i7_10(depth: Int64): Bool {
        if (depth <= 0i64) {
            return true
        }
        let v884990: String = "hello world"
        let obj1055075 = Clazz_345434()
        obj1055075.analyze_i10_1(depth - 1i64)
        this.serialize_i14_0(depth - 1i64)
        this.calculate_i7_1(depth - 1i64)
        this.analyze_i10_1(depth - 1i64)
        obj1055075.setValue_i1_0(depth - 1i64)
        this.compute_i7_0(depth - 1i64)
        obj1055075.checkState_i7_4(depth - 1i64)
        Clazz_345434.create_O6(depth - 1i64)
        this.serialize_i14_0(depth - 1i64)
        Clazz_345434.create_O6(depth - 1i64)
        obj1055075.initialize_i10_2(depth - 1i64)
        this.calculate_i7_1(depth - 1i64)
        this.compute_i7_0(depth - 1i64)
        return false
    }

    public open func analyze_i10_1(depth: Int64): Float32 {
        if (depth <= 0i64) {
            return 3.140000f32
        }
        let v1015271: Float64 = 114.514000f64
        this.checkState_i7_4(depth - 1i64)
        let obj9772117 = Clazz_345434()
        obj9772117.execute_i7_9(depth - 1i64)
        obj9772117.execute_i7_9(depth - 1i64)
        this.update_i7_10(depth - 1i64)
        this.checkState_i7_4(depth - 1i64)
        this.compute_i7_0(depth - 1i64)
        this.update_i7_10(depth - 1i64)
        obj9772117.compute_i7_0(depth - 1i64)
        this.synthesize_i10_3(depth - 1i64)
        this.synthesize_i10_3(depth - 1i64)
        Clazz_345434.create_O6(depth - 1i64)
        obj9772117.setValue_i1_0(depth - 1i64)
        this.synthesize_i10_3(depth - 1i64)
        obj9772117.calculate_i14_3(depth - 1i64)
        obj9772117.compute_i10_0(depth - 1i64)
        obj9772117.analyze_i10_1(depth - 1i64)
        this.compute_i7_0(depth - 1i64)
        return 3.140000f32
    }

    public open func initialize_i10_2(depth: Int64): Rune {
        if (depth <= 0i64) {
            return Rune(82)
        }
        this.serialize_i14_0(depth - 1i64)
        this.compare_i1_1(depth - 1i64)
        this.update_i7_10(depth - 1i64)
        let obj10788106 = Clazz_345434()
        obj10788106.calculate_i14_3(depth - 1i64)
        Clazz_345434.create_O6(depth - 1i64)
        this.compare_i1_1(depth - 1i64)
        this.calculate_i7_1(depth - 1i64)
        obj10788106.setValue_i1_0(depth - 1i64)
        this.analyze_i10_1(depth - 1i64)
        this.synthesize_i10_3(depth - 1i64)
        obj10788106.evaluate_i7_5(depth - 1i64)
        this.serialize_i14_0(depth - 1i64)
        obj10788106.compute_i7_0(depth - 1i64)
        this.compare_i1_1(depth - 1i64)
        obj10788106.initialize_i10_2(depth - 1i64)
        this.setValue_i1_0(depth - 1i64)
        return Rune(82)
    }

    public open func synthesize_i10_3(depth: Int64): Int16 {
        if (depth <= 0i64) {
            return 42i16
        }
        let obj8449104 = Clazz_345434()
        obj8449104.analyze_i10_1(depth - 1i64)
        this.serialize_i14_0(depth - 1i64)
        Clazz_345434.create_O6(depth - 1i64)
        this.analyze_i10_1(depth - 1i64)
        obj8449104.update_i7_10(depth - 1i64)
        this.checkState_i7_4(depth - 1i64)
        obj8449104.handleEvent_i7_2(depth - 1i64)
        this.serialize_i14_0(depth - 1i64)
        obj8449104.compare_i1_1(depth - 1i64)
        obj8449104.compute_i7_0(depth - 1i64)
        obj8449104.handleEvent_i7_2(depth - 1i64)
        this.compute_i7_0(depth - 1i64)
        obj8449104.setValue_i1_0(depth - 1i64)
        obj8449104.setValue_i1_0(depth - 1i64)
        this.initialize_i10_2(depth - 1i64)
        obj8449104.calculate_i14_3(depth - 1i64)
        obj8449104.handleEvent_i7_2(depth - 1i64)
        obj8449104.calculate_i7_1(depth - 1i64)
        return 42i16
    }

    public open func setValue_i1_0(depth: Int64): Float64 {
        if (depth <= 0i64) {
            return 114.514000f64
        }
        this.update_i7_10(depth - 1i64)
        this.synthesize_i10_3(depth - 1i64)
        this.compute_i7_0(depth - 1i64)
        this.checkState_i7_4(depth - 1i64)
        this.initialize_i10_2(depth - 1i64)
        let obj1185751 = Clazz_345434()
        obj1185751.handleEvent_i7_2(depth - 1i64)
        this.analyze_i10_1(depth - 1i64)
        this.compare_i1_1(depth - 1i64)
        obj1185751.update_i7_10(depth - 1i64)
        this.compare_i1_1(depth - 1i64)
        this.analyze_i10_1(depth - 1i64)
        obj1185751.serialize_i14_0(depth - 1i64)
        this.calculate_i7_1(depth - 1i64)
        obj1185751.compute_i7_0(depth - 1i64)
        obj1185751.resolve_i7_8(depth - 1i64)
        obj1185751.evaluate_i7_5(depth - 1i64)
        return 114.514000f64
    }

    public open func compare_i1_1(depth: Int64): Int64 {
        if (depth <= 0i64) {
            return 114514i64
        }
        let v7510797: Float64 = 114.514000f64
        this.calculate_i7_1(depth - 1i64)
        this.checkState_i7_4(depth - 1i64)
        this.serialize_i14_0(depth - 1i64)
        let obj112107122 = Clazz_345434()
        obj112107122.synthesize_i10_3(depth - 1i64)
        obj112107122.compute_i10_0(depth - 1i64)
        this.compute_i7_0(depth - 1i64)
        this.calculate_i7_1(depth - 1i64)
        this.calculate_i7_1(depth - 1i64)
        this.serialize_i14_0(depth - 1i64)
        obj112107122.calculate_i14_3(depth - 1i64)
        obj112107122.compare_i1_1(depth - 1i64)
        obj112107122.calculate_i14_3(depth - 1i64)
        obj112107122.process_i7_3(depth - 1i64)
        obj112107122.initialize_i10_2(depth - 1i64)
        this.initialize_i10_2(depth - 1i64)
        return 114514i64
    }
}

public func gfunc_818491(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v78108117: String = "hello world"
    let v72116104: Int64 = 114514i64
    gfunc_818412(depth - 1i64)
    gfunc_818412(depth - 1i64)
    Clazz_345434.create_O6(depth - 1i64)
    let obj1185751 = Clazz_345434()
    obj1185751.checkState_i7_4(depth - 1i64)
    let obj1217254 = Clazz_345458()
    obj1217254.update_i7_10(depth - 1i64)
}
