/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

internal package corp::package_fuzz.com.bs.service.util

import corp::app_1.com.bs.Clazz_345425
import corp::package_fuzz.com.bs.service.util.impl.Clazz_345435
import corp::pkg_lib_1.com.bs.core.Clazz_345467
import corp::pkg_lib_3.com.bs.core.Clazz_345458
import corp::pkg_lib_3.com.bs.domain.Clazz_345441
import corp::pkg_lib_3.com.bs.domain.Clazz_345441
import corp::pkg_lib_3.com.bs.core.Clazz_345458
import corp::pkg_lib_3.com.bs.service.gfunc_818476
import corp::pkg_lib_3.com.bs.domain.gfunc_818490
import corp::app_1.com.bs.data.gfunc_818411
import corp::pkg_lib_3.com.bs.domain.gfunc_818488
import corp::pkg_lib_1.com.bs.gfunc_818435

public class Clazz_345452 {
    public Clazz_345452(public let f_C14_600_96859: Rune) {
    }
    public func compute_i7_0(depth: Int64): Bool {
        if (depth <= 0i64) {
            return true
        }
        let v7869104: Float64 = 114.514000f64
        this.buildResult_i2_2(depth - 1i64)
        this.setValue_i7_7(depth - 1i64)
        Clazz_345441.create_C3(depth - 1i64)
        let obj10599118 = Clazz_345458()
        obj10599118.setValue_i1_0(depth - 1i64)
        this.checkState_i7_4(depth - 1i64)
        return false
    }

    public func calculate_i7_1(depth: Int64): Bool {
        if (depth <= 0i64) {
            return true
        }
        Clazz_345441.create_C3(depth - 1i64)
        this.setValue_i7_7(depth - 1i64)
        let obj776797 = Clazz_345435()
        obj776797.initialize_i10_2(depth - 1i64)
        let obj69109112 = Clazz_345458()
        obj69109112.analyze_i10_1(depth - 1i64)
        this.buildResult_i2_2(depth - 1i64)
        this.setValue_i1_0(depth - 1i64)
        this.handleEvent_i7_2(depth - 1i64)
        this.setValue_i1_0(depth - 1i64)
        Clazz_345441.create_C3(depth - 1i64)
        this.update_i7_10(depth - 1i64)
        return true
    }

    public func handleEvent_i7_2(depth: Int64): Bool {
        if (depth <= 0i64) {
            return false
        }
        this.resolve_i7_8(depth - 1i64)
        this.compute_i10_0(depth - 1i64)
        this.evaluate_i7_5(depth - 1i64)
        let obj10875101 = Clazz_345435()
        obj10875101.getValue_i6_4(depth - 1i64)
        this.initialize_i10_2(depth - 1i64)
        this.transform_i7_6(depth - 1i64)
        let obj8457106 = Clazz_345458()
        obj8457106.synthesize_i10_3(depth - 1i64)
        return false
    }

    public func process_i7_3(depth: Int64): Bool {
        if (depth <= 0i64) {
            return true
        }
        let v88113106: Float64 = 114.514000f64
        let v11957102: Int64 = 114514i64
        this.f_C14_600_96859
        Clazz_345441.create_C3(depth - 1i64)
        let obj1045782 = Clazz_345458()
        obj1045782.checkState_i7_4(depth - 1i64)
        obj1045782.synthesize_i10_3(depth - 1i64)
        this.buildResult_i2_2(depth - 1i64)
        this.update_i7_10(depth - 1i64)
        Clazz_345441.create_C3(depth - 1i64)
        let obj1154887 = Clazz_345430()
        obj1154887.getValue_i6_2(depth - 1i64)
        obj1154887.serialize_i6_6(depth - 1i64)
        this.initialize_i10_2(depth - 1i64)
        this.calculate_i7_1(depth - 1i64)
        this.query_i2_3(depth - 1i64)
        this.query_i2_3(depth - 1i64)
        Clazz_345441.create_C3(depth - 1i64)
        this.handleEvent_i7_2(depth - 1i64)
        Clazz_345441.create_C3(depth - 1i64)
        Clazz_345441.create_C3(depth - 1i64)
        this.buildResult_i2_2(depth - 1i64)
        this.setValue_i1_0(depth - 1i64)
        this.transform_i7_6(depth - 1i64)
        return false
    }

    public open func checkState_i7_4(depth: Int64): Float32 {
        if (depth <= 0i64) {
            return 3.140000f32
        }
        let v70115111: Bool = true
        this.compare_i1_1(depth - 1i64)
        Clazz_345441.create_C3(depth - 1i64)
        let obj665567 = Clazz_345458()
        obj665567.compute_i7_0(depth - 1i64)
        obj665567.analyze_i10_1(depth - 1i64)
        obj665567.compare_i1_1(depth - 1i64)
        let obj7372117 = Clazz_345430()
        obj7372117.analyze_i6_3(depth - 1i64)
        Clazz_345441.create_C3(depth - 1i64)
        this.initialize_i10_2(depth - 1i64)
        this.calculate_i7_1(depth - 1i64)
        this.synthesize_i10_3(depth - 1i64)
        obj665567.serialize_i14_0(depth - 1i64)
        this.evaluate_i7_5(depth - 1i64)
        obj665567.analyze_i10_1(depth - 1i64)
        Clazz_345441.create_C3(depth - 1i64)
        this.execute_i7_9(depth - 1i64)
        Clazz_345441.create_C3(depth - 1i64)
        return 3.140000f32
    }

    public func evaluate_i7_5(depth: Int64): String {
        if (depth <= 0i64) {
            return "hello world"
        }
        let v1135371: String = "hello world"
        this.f_C14_600_96859
        this.calculate_i7_1(depth - 1i64)
        this.handleEvent_i7_2(depth - 1i64)
        Clazz_345441.create_C3(depth - 1i64)
        this.checkState_i7_4(depth - 1i64)
        Clazz_345441.create_C3(depth - 1i64)
        let obj7580112 = Clazz_345435()
        obj7580112.serialize_i6_6(depth - 1i64)
        obj7580112.serialize_i6_6(depth - 1i64)
        this.compare_i1_1(depth - 1i64)
        this.transform_i7_6(depth - 1i64)
        return "hello world"
    }

    public func transform_i7_6(depth: Int64): Bool {
        if (depth <= 0i64) {
            return false
        }
        let obj1007278 = Clazz_345430()
        obj1007278.serialize_i6_6(depth - 1i64)
        this.synthesize_i10_3(depth - 1i64)
        let obj83121106 = Clazz_345435()
        obj83121106.getValue_i6_4(depth - 1i64)
        this.buildResult_i1_3(depth - 1i64)
        Clazz_345441.create_C3(depth - 1i64)
        let obj1195688 = Clazz_345458()
        obj1195688.initialize_i10_2(depth - 1i64)
        return true
    }

    public func setValue_i7_7(depth: Int64): Int16 {
        if (depth <= 0i64) {
            return 42i16
        }
        let v12266117: Bool = false
        this.compute_i7_0(depth - 1i64)
        let obj997257 = Clazz_345458()
        obj997257.checkState_i7_4(depth - 1i64)
        this.setValue_i1_0(depth - 1i64)
        let obj1037854 = Clazz_345430()
        obj1037854.serialize_i6_6(depth - 1i64)
        this.calculate_i7_1(depth - 1i64)
        obj997257.serialize_i14_0(depth - 1i64)
        let obj10310173 = Clazz_345435()
        obj10310173.getValue_i6_4(depth - 1i64)
        obj10310173.getValue_i6_4(depth - 1i64)
        return 42i16
    }

    public func resolve_i7_8(depth: Int64): Bool {
        if (depth <= 0i64) {
            return false
        }
        let v11210268: Int64 = 114514i64
        let v68117103: Bool = true
        let obj81109112 = Clazz_345458()
        obj81109112.serialize_i14_0(depth - 1i64)
        obj81109112.serialize_i14_0(depth - 1i64)
        this.setValue_i1_0(depth - 1i64)
        this.compare_i1_1(depth - 1i64)
        this.synthesize_i10_3(depth - 1i64)
        this.process_i7_3(depth - 1i64)
        return false
    }

    public func execute_i7_9(depth: Int64): Bool {
        if (depth <= 0i64) {
            return false
        }
        let v8749112: Bool = true
        let v6574116: Float64 = 114.514000f64
        this.transform_i7_6(depth - 1i64)
        let obj897978 = Clazz_345435()
        obj897978.getValue_i6_4(depth - 1i64)
        obj897978.serialize_i6_6(depth - 1i64)
        this.initialize_i10_2(depth - 1i64)
        obj897978.serialize_i6_6(depth - 1i64)
        let obj100114113 = Clazz_345458()
        obj100114113.initialize_i10_2(depth - 1i64)
        this.checkState_i7_4(depth - 1i64)
        this.transform_i7_6(depth - 1i64)
        obj897978.initialize_i10_2(depth - 1i64)
        obj100114113.analyze_i10_1(depth - 1i64)
        Clazz_345441.create_C3(depth - 1i64)
        return false
    }

    public func update_i7_10(depth: Int64): Bool {
        if (depth <= 0i64) {
            return false
        }
        let v844976: Float64 = 114.514000f64
        let obj6776109 = Clazz_345458()
        obj6776109.setValue_i1_0(depth - 1i64)
        Clazz_345441.create_C3(depth - 1i64)
        this.setValue_i1_0(depth - 1i64)
        this.setValue_i2_1(depth - 1i64)
        Clazz_345441.create_C3(depth - 1i64)
        obj6776109.synthesize_i10_3(depth - 1i64)
        this.synthesize_i10_3(depth - 1i64)
        Clazz_345441.create_C3(depth - 1i64)
        obj6776109.initialize_i10_2(depth - 1i64)
        Clazz_345441.create_C3(depth - 1i64)
        let obj1215349 = Clazz_345430()
        obj1215349.getValue_i6_4(depth - 1i64)
        obj6776109.compare_i1_1(depth - 1i64)
        return true
    }

    public func compute_i10_0(depth: Int64): String {
        if (depth <= 0i64) {
            return "hello world"
        }
        let v10583105: String = "hello world"
        let v12110167: Bool = false
        this.f_C14_600_96859
        this.transform_i7_6(depth - 1i64)
        this.initialize_i10_2(depth - 1i64)
        Clazz_345441.create_C3(depth - 1i64)
        this.compute_i7_0(depth - 1i64)
        this.setValue_i1_0(depth - 1i64)
        let obj826769 = Clazz_345458()
        obj826769.initialize_i10_2(depth - 1i64)
        let obj110118105 = Clazz_345435()
        obj110118105.getValue_i6_4(depth - 1i64)
        this.execute_i7_9(depth - 1i64)
        this.setValue_i1_0(depth - 1i64)
        Clazz_345441.create_C3(depth - 1i64)
        this.compute_i7_0(depth - 1i64)
        this.checkState_i7_4(depth - 1i64)
        this.buildResult_i2_2(depth - 1i64)
        this.process_i7_3(depth - 1i64)
        this.transform_i7_6(depth - 1i64)
        return "hello world"
    }

    public func analyze_i10_1(depth: Int64): Float32 {
        if (depth <= 0i64) {
            return 3.140000f32
        }
        let v7350105: Float64 = 114.514000f64
        let v887288: Int64 = 114514i64
        this.compute_i10_0(depth - 1i64)
        this.handleEvent_i7_2(depth - 1i64)
        Clazz_345441.create_C3(depth - 1i64)
        this.process_i7_3(depth - 1i64)
        this.buildResult_i1_3(depth - 1i64)
        Clazz_345441.create_C3(depth - 1i64)
        this.setValue_i1_0(depth - 1i64)
        let obj10211567 = Clazz_345435()
        obj10211567.initialize_i10_2(depth - 1i64)
        let obj8111499 = Clazz_345430()
        obj8111499.analyze_i6_3(depth - 1i64)
        this.initialize_i10_2(depth - 1i64)
        return 3.140000f32
    }

    public func initialize_i10_2(depth: Int64): Rune {
        if (depth <= 0i64) {
            return Rune(82)
        }
        this.compute_i7_0(depth - 1i64)
        this.update_i7_10(depth - 1i64)
        let obj9083117 = Clazz_345458()
        obj9083117.checkState_i7_4(depth - 1i64)
        this.synthesize_i10_3(depth - 1i64)
        this.execute_i7_9(depth - 1i64)
        let obj8176112 = Clazz_345430()
        obj8176112.getValue_i6_4(depth - 1i64)
        let obj79100103 = Clazz_345435()
        obj79100103.getValue_i6_4(depth - 1i64)
        obj9083117.serialize_i14_0(depth - 1i64)
        return Rune(82)
    }

    public func synthesize_i10_3(depth: Int64): Int16 {
        if (depth <= 0i64) {
            return 42i16
        }
        let v1125057: String = "hello world"
        this.transform_i7_6(depth - 1i64)
        this.setValue_i2_1(depth - 1i64)
        Clazz_345441.create_C3(depth - 1i64)
        let obj1077383 = Clazz_345430()
        obj1077383.getValue_i6_4(depth - 1i64)
        let obj10310769 = Clazz_345458()
        obj10310769.update_i7_10(depth - 1i64)
        this.process_i7_3(depth - 1i64)
        obj1077383.initialize_i10_2(depth - 1i64)
        Clazz_345441.create_C3(depth - 1i64)
        obj10310769.synthesize_i10_3(depth - 1i64)
        this.setValue_i7_7(depth - 1i64)
        this.compute_i7_0(depth - 1i64)
        return 42i16
    }

    public func setValue_i1_0(depth: Int64): Float64 {
        if (depth <= 0i64) {
            return 114.514000f64
        }
        let v1135073: Int64 = 114514i64
        this.f_C14_600_96859
        Clazz_345441.create_C3(depth - 1i64)
        this.query_i2_3(depth - 1i64)
        Clazz_345441.create_C3(depth - 1i64)
        let obj10270101 = Clazz_345430()
        obj10270101.initialize_i10_2(depth - 1i64)
        let obj8354104 = Clazz_345458()
        obj8354104.calculate_i7_1(depth - 1i64)
        return 114.514000f64
    }

    public func compare_i1_1(depth: Int64): Int64 {
        if (depth <= 0i64) {
            return 114514i64
        }
        let v838399: Bool = false
        this.f_C14_600_96859
        let obj727999 = Clazz_345430()
        obj727999.serialize_i6_6(depth - 1i64)
        this.update_i7_10(depth - 1i64)
        let obj88104115 = Clazz_345435()
        obj88104115.getValue_i6_4(depth - 1i64)
        this.setValue_i7_7(depth - 1i64)
        this.execute_i7_9(depth - 1i64)
        obj727999.serialize_i6_6(depth - 1i64)
        let obj6975121 = Clazz_345458()
        obj6975121.checkState_i7_4(depth - 1i64)
        obj6975121.synthesize_i10_3(depth - 1i64)
        return 114514i64
    }

    public func buildResult_i1_3(depth: Int64): UInt16 {
        if (depth <= 0i64) {
            return 42u16
        }
        let v116114103: String = "hello world"
        let v89113114: String = "hello world"
        this.f_C14_600_96859
        let obj11110065 = Clazz_345458()
        obj11110065.serialize_i14_0(depth - 1i64)
        obj11110065.setValue_i1_0(depth - 1i64)
        this.initialize_i10_2(depth - 1i64)
        obj11110065.update_i7_10(depth - 1i64)
        this.compute_i7_0(depth - 1i64)
        return 42u16
    }

    public func setValue_i2_1(depth: Int64): Unit {
        if (depth <= 0i64) {
            return
        }
        let v10756112: Float64 = 114.514000f64
        let v1217268: Float64 = 114.514000f64
        let obj82102112 = Clazz_345435()
        obj82102112.initialize_i10_2(depth - 1i64)
        Clazz_345441.create_C3(depth - 1i64)
        let obj10698105 = Clazz_345430()
        obj10698105.serialize_i6_6(depth - 1i64)
        this.checkState_i7_4(depth - 1i64)
        obj82102112.serialize_i6_6(depth - 1i64)
        this.calculate_i7_1(depth - 1i64)
        this.update_i7_10(depth - 1i64)
        this.setValue_i1_0(depth - 1i64)
        this.resolve_i7_8(depth - 1i64)
        obj10698105.serialize_i6_6(depth - 1i64)
    }

    public func buildResult_i2_2(depth: Int64): Float64 {
        if (depth <= 0i64) {
            return 114.514000f64
        }
        let obj869088 = Clazz_345435()
        obj869088.initialize_i10_2(depth - 1i64)
        Clazz_345441.create_C3(depth - 1i64)
        this.buildResult_i1_3(depth - 1i64)
        let obj8854101 = Clazz_345458()
        obj8854101.update_i7_10(depth - 1i64)
        this.compute_i10_0(depth - 1i64)
        this.evaluate_i7_5(depth - 1i64)
        this.initialize_i10_2(depth - 1i64)
        Clazz_345441.create_C3(depth - 1i64)
        this.handleEvent_i7_2(depth - 1i64)
        this.evaluate_i7_5(depth - 1i64)
        Clazz_345441.create_C3(depth - 1i64)
        let obj1037485 = Clazz_345430()
        obj1037485.getValue_i6_4(depth - 1i64)
        this.setValue_i2_1(depth - 1i64)
        obj8854101.synthesize_i10_3(depth - 1i64)
        this.synthesize_i10_3(depth - 1i64)
        return 114.514000f64
    }

    public func query_i2_3(depth: Int64): Float64 {
        if (depth <= 0i64) {
            return 114.514000f64
        }
        let v70117117: Bool = false
        let v786675: Int64 = 114514i64
        this.f_C14_600_96859
        let obj867190 = Clazz_345430()
        obj867190.serialize_i6_6(depth - 1i64)
        let obj7381109 = Clazz_345458()
        obj7381109.compare_i1_1(depth - 1i64)
        obj7381109.initialize_i10_2(depth - 1i64)
        Clazz_345441.create_C3(depth - 1i64)
        let obj6511989 = Clazz_345435()
        obj6511989.getValue_i6_4(depth - 1i64)
        this.initialize_i10_2(depth - 1i64)
        obj6511989.initialize_i10_2(depth - 1i64)
        Clazz_345441.create_C3(depth - 1i64)
        obj7381109.synthesize_i10_3(depth - 1i64)
        Clazz_345441.create_C3(depth - 1i64)
        obj7381109.compare_i1_1(depth - 1i64)
        this.handleEvent_i7_2(depth - 1i64)
        obj867190.initialize_i10_2(depth - 1i64)
        this.analyze_i10_1(depth - 1i64)
        return 114.514000f64
    }
}

public func gfunc_818388(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v1216685: Bool = true
    gfunc_818476(depth - 1i64)
    gfunc_818490(depth - 1i64)
    gfunc_818411(depth - 1i64)
    gfunc_818488(depth - 1i64)
    gfunc_818435(depth - 1i64)
    gfunc_818476(depth - 1i64)
}
