/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

internal package corp::pkg_lib_1.com.bs.service.util.config

import corp::pkg_macro_1.mfunc_868621
import corp::pkg_macro_0.mfunc_868617
import corp::app_1.com.bs.Clazz_345425
import corp::pkg_lib_1.com.bs.core.Clazz_345467
import corp::pkg_lib_1.com.bs.domain.Clazz_345429
import corp::pkg_lib_1.com.bs.service.Clazz_345449
import corp::pkg_lib_1.com.bs.service.Clazz_345449

@mfunc_868621
public open class Clazz_345428 {
    public Clazz_345428(public var f_O0_560_13431: Float32, public var f_O0_561_666595: Rune) {
    }
    @mfunc_868617
    public open func serialize_i14_0(depth: Int64): Float64 {
        if (depth <= 0i64) {
            return 114.514000f64
        }
        let v1027572: Bool = false
        let v11299100: String = "hello world"
        let obj7785114 = Clazz_345436(114514i64, 114514i64)
        obj7785114.compare_i3_2(depth - 1i64)
        this.resolve_i7_8(depth - 1i64)
        this.execute_i7_9(depth - 1i64)
        this.buildResult_i1_3(depth - 1i64)
        this.buildResult_i1_3(depth - 1i64)
        return 114.514000f64
    }

    public open func synthesize_i14_2(depth: Int64): UInt8 {
        if (depth <= 0i64) {
            return 42u8
        }
        this.analyze_i10_1(depth - 1i64)
        this.checkState_i7_4(depth - 1i64)
        let obj89107104 = Clazz_345449()
        obj89107104.query_i3_10(depth - 1i64)
        obj89107104.resolve_i3_9(depth - 1i64)
        let obj10855119 = Clazz_345436(114514i64, 114514i64)
        obj10855119.calculate_i3_5(depth - 1i64)
        this.buildResult_i1_3(depth - 1i64)
        obj10855119.buildResult_i3_8(depth - 1i64)
        this.execute_i7_9(depth - 1i64)
        this.evaluate_i7_5(depth - 1i64)
        this.initialize_i10_2(depth - 1i64)
        obj89107104.buildResult_i3_8(depth - 1i64)
        this.resolve_i7_8(depth - 1i64)
        obj10855119.convert_i3_6(depth - 1i64)
        obj10855119.calculate_i3_5(depth - 1i64)
        return 42u8
    }

    public open func calculate_i14_3(depth: Int64): Unit {
        if (depth <= 0i64) {
            return
        }
        let v10155106: Int64 = 114514i64
        let v998471: String = "hello world"
        this.f_O0_560_13431 = 3.140000f32
        this.execute_i7_9(depth - 1i64)
        this.serialize_i14_0(depth - 1i64)
        let obj748675 = Clazz_345449()
        obj748675.query_i3_3(depth - 1i64)
        obj748675.buildResult_i3_8(depth - 1i64)
        obj748675.resolve_i3_9(depth - 1i64)
        this.compute_i7_0(depth - 1i64)
        let obj11782105 = Clazz_345436(114514i64, 114514i64)
        obj11782105.convert_i3_6(depth - 1i64)
        this.setValue_i1_0(depth - 1i64)
        obj11782105.compare_i3_2(depth - 1i64)
        obj748675.compare_i3_2(depth - 1i64)
        obj748675.resolve_i3_9(depth - 1i64)
        this.compute_i7_0(depth - 1i64)
        obj748675.buildResult_i3_8(depth - 1i64)
        this.calculate_i7_1(depth - 1i64)
        obj11782105.execute_i3_0(depth - 1i64)
        this.update_i7_10(depth - 1i64)
        obj11782105.compare_i3_2(depth - 1i64)
    }

    public open func compute_i7_0(depth: Int64): Bool {
        if (depth <= 0i64) {
            return false
        }
        let obj10585102 = Clazz_345436(114514i64, 114514i64)
        obj10585102.analyze_i3_4(depth - 1i64)
        this.serialize_i14_0(depth - 1i64)
        obj10585102.resolve_i3_1(depth - 1i64)
        let obj7978101 = Clazz_345449()
        obj7978101.query_i3_3(depth - 1i64)
        this.evaluate_i7_5(depth - 1i64)
        obj7978101.query_i3_10(depth - 1i64)
        obj7978101.resolve_i3_9(depth - 1i64)
        obj7978101.convert_i3_6(depth - 1i64)
        obj7978101.query_i3_3(depth - 1i64)
        obj7978101.resolve_i3_9(depth - 1i64)
        this.transform_i7_6(depth - 1i64)
        obj7978101.convert_i3_6(depth - 1i64)
        obj10585102.compare_i3_2(depth - 1i64)
        this.update_i7_10(depth - 1i64)
        obj7978101.resolve_i3_9(depth - 1i64)
        this.buildResult_i1_3(depth - 1i64)
        this.calculate_i7_1(depth - 1i64)
        this.evaluate_i7_5(depth - 1i64)
        return true
    }

    public open func calculate_i7_1(depth: Int64): Bool {
        if (depth <= 0i64) {
            return false
        }
        let v748871: Float64 = 114.514000f64
        this.transform_i7_6(depth - 1i64)
        this.synthesize_i14_2(depth - 1i64)
        this.synthesize_i10_3(depth - 1i64)
        this.update_i7_10(depth - 1i64)
        let obj755169 = Clazz_345436(114514i64, 114514i64)
        obj755169.buildResult_i3_8(depth - 1i64)
        this.setValue_i1_0(depth - 1i64)
        obj755169.compare_i3_2(depth - 1i64)
        this.synthesize_i10_3(depth - 1i64)
        this.checkState_i7_4(depth - 1i64)
        return false
    }

    public open func handleEvent_i7_2(depth: Int64): Bool {
        if (depth <= 0i64) {
            return true
        }
        this.f_O0_560_13431 = 3.140000f32
        this.compare_i1_1(depth - 1i64)
        let obj8110049 = Clazz_345449()
        obj8110049.query_i3_3(depth - 1i64)
        this.synthesize_i14_2(depth - 1i64)
        this.synthesize_i10_3(depth - 1i64)
        this.resolve_i7_8(depth - 1i64)
        obj8110049.convert_i3_6(depth - 1i64)
        return true
    }

    public open func process_i7_3(depth: Int64): Bool {
        if (depth <= 0i64) {
            return true
        }
        let v6875118: Bool = true
        this.compare_i1_1(depth - 1i64)
        let obj767775 = Clazz_345436(114514i64, 114514i64)
        obj767775.compare_i3_2(depth - 1i64)
        let obj767668 = Clazz_345449()
        obj767668.query_i3_3(depth - 1i64)
        this.evaluate_i7_5(depth - 1i64)
        this.synthesize_i14_2(depth - 1i64)
        obj767775.calculate_i3_5(depth - 1i64)
        this.synthesize_i10_3(depth - 1i64)
        return false
    }

    public open func checkState_i7_4(depth: Int64): Float32 {
        if (depth <= 0i64) {
            return 3.140000f32
        }
        let v10410177: Int64 = 114514i64
        let obj757978 = Clazz_345436(114514i64, 114514i64)
        obj757978.resolve_i3_1(depth - 1i64)
        this.setValue_i7_7(depth - 1i64)
        this.initialize_i10_2(depth - 1i64)
        obj757978.analyze_i3_4(depth - 1i64)
        let obj83102101 = Clazz_345449()
        obj83102101.resolve_i3_9(depth - 1i64)
        obj757978.calculate_i3_5(depth - 1i64)
        obj83102101.convert_i3_6(depth - 1i64)
        obj83102101.execute_i3_0(depth - 1i64)
        obj757978.resolve_i3_9(depth - 1i64)
        obj83102101.convert_i3_6(depth - 1i64)
        this.resolve_i7_8(depth - 1i64)
        return 3.140000f32
    }

    public open func evaluate_i7_5(depth: Int64): String {
        if (depth <= 0i64) {
            return "hello world"
        }
        let obj12111871 = Clazz_345436(114514i64, 114514i64)
        obj12111871.query_i3_3(depth - 1i64)
        let obj7270114 = Clazz_345449()
        obj7270114.resolve_i3_9(depth - 1i64)
        obj12111871.convert_i3_6(depth - 1i64)
        this.setValue_i1_0(depth - 1i64)
        obj12111871.convert_i3_6(depth - 1i64)
        obj7270114.query_i3_3(depth - 1i64)
        this.execute_i7_9(depth - 1i64)
        this.synthesize_i14_2(depth - 1i64)
        this.resolve_i7_8(depth - 1i64)
        this.calculate_i7_1(depth - 1i64)
        obj12111871.calculate_i3_5(depth - 1i64)
        this.synthesize_i14_2(depth - 1i64)
        this.compute_i7_0(depth - 1i64)
        this.serialize_i14_0(depth - 1i64)
        this.execute_i7_9(depth - 1i64)
        this.calculate_i7_1(depth - 1i64)
        this.setValue_i7_7(depth - 1i64)
        return "hello world"
    }

    public open func transform_i7_6(depth: Int64): Bool {
        if (depth <= 0i64) {
            return false
        }
        let obj10710498 = Clazz_345436(114514i64, 114514i64)
        obj10710498.calculate_i3_5(depth - 1i64)
        this.synthesize_i14_2(depth - 1i64)
        obj10710498.convert_i3_6(depth - 1i64)
        obj10710498.resolve_i3_1(depth - 1i64)
        let obj1104853 = Clazz_345449()
        obj1104853.resolve_i3_9(depth - 1i64)
        obj1104853.query_i3_3(depth - 1i64)
        obj1104853.buildResult_i3_8(depth - 1i64)
        this.analyze_i10_1(depth - 1i64)
        this.analyze_i10_1(depth - 1i64)
        this.serialize_i14_0(depth - 1i64)
        this.compute_i10_0(depth - 1i64)
        obj10710498.resolve_i3_9(depth - 1i64)
        return true
    }

    public open func setValue_i7_7(depth: Int64): Int16 {
        if (depth <= 0i64) {
            return 42i16
        }
        let v868975: Int64 = 114514i64
        this.process_i7_3(depth - 1i64)
        this.serialize_i14_0(depth - 1i64)
        let obj10511255 = Clazz_345449()
        obj10511255.convert_i3_6(depth - 1i64)
        this.compare_i1_1(depth - 1i64)
        this.serialize_i14_0(depth - 1i64)
        this.calculate_i14_3(depth - 1i64)
        let obj716868 = Clazz_345436(114514i64, 114514i64)
        obj716868.resolve_i3_9(depth - 1i64)
        obj716868.query_i3_3(depth - 1i64)
        obj716868.compare_i3_2(depth - 1i64)
        this.compute_i7_0(depth - 1i64)
        obj10511255.query_i3_3(depth - 1i64)
        this.compute_i10_0(depth - 1i64)
        obj10511255.query_i3_3(depth - 1i64)
        obj10511255.query_i3_3(depth - 1i64)
        return 42i16
    }

    public open func resolve_i7_8(depth: Int64): Bool {
        if (depth <= 0i64) {
            return false
        }
        let v10899100: Float64 = 114.514000f64
        let obj113119104 = Clazz_345449()
        obj113119104.convert_i3_6(depth - 1i64)
        let obj1086868 = Clazz_345436(114514i64, 114514i64)
        obj1086868.query_i3_3(depth - 1i64)
        this.evaluate_i7_5(depth - 1i64)
        obj1086868.buildResult_i3_8(depth - 1i64)
        obj113119104.execute_i3_0(depth - 1i64)
        this.checkState_i7_4(depth - 1i64)
        this.calculate_i14_3(depth - 1i64)
        this.transform_i7_6(depth - 1i64)
        this.calculate_i14_3(depth - 1i64)
        obj113119104.convert_i3_6(depth - 1i64)
        obj1086868.execute_i3_0(depth - 1i64)
        obj113119104.buildResult_i3_8(depth - 1i64)
        obj113119104.query_i3_3(depth - 1i64)
        obj1086868.compare_i3_2(depth - 1i64)
        return false
    }

    public open func execute_i7_9(depth: Int64): Bool {
        if (depth <= 0i64) {
            return true
        }
        let v9769105: String = "hello world"
        let v656772: Float64 = 114.514000f64
        let obj10257110 = Clazz_345436(114514i64, 114514i64)
        obj10257110.execute_i3_0(depth - 1i64)
        this.synthesize_i14_2(depth - 1i64)
        this.evaluate_i7_5(depth - 1i64)
        this.transform_i7_6(depth - 1i64)
        this.synthesize_i10_3(depth - 1i64)
        obj10257110.calculate_i3_5(depth - 1i64)
        this.checkState_i7_4(depth - 1i64)
        this.buildResult_i1_3(depth - 1i64)
        obj10257110.buildResult_i3_8(depth - 1i64)
        obj10257110.convert_i3_6(depth - 1i64)
        obj10257110.calculate_i3_5(depth - 1i64)
        obj10257110.query_i3_3(depth - 1i64)
        obj10257110.query_i3_10(depth - 1i64)
        return false
    }

    public open func update_i7_10(depth: Int64): Bool {
        if (depth <= 0i64) {
            return false
        }
        let obj684881 = Clazz_345436(114514i64, 114514i64)
        obj684881.convert_i3_6(depth - 1i64)
        obj684881.buildResult_i3_8(depth - 1i64)
        this.compute_i10_0(depth - 1i64)
        obj684881.calculate_i3_5(depth - 1i64)
        let obj7711970 = Clazz_345449()
        obj7711970.compare_i3_2(depth - 1i64)
        obj684881.execute_i3_0(depth - 1i64)
        this.resolve_i7_8(depth - 1i64)
        obj684881.execute_i3_0(depth - 1i64)
        obj684881.buildResult_i3_8(depth - 1i64)
        this.buildResult_i1_3(depth - 1i64)
        return false
    }

    public open func compute_i10_0(depth: Int64): String {
        if (depth <= 0i64) {
            return "hello world"
        }
        let v1225757: String = "hello world"
        this.f_O0_561_666595
        this.transform_i7_6(depth - 1i64)
        this.evaluate_i7_5(depth - 1i64)
        let obj10911969 = Clazz_345449()
        obj10911969.query_i3_10(depth - 1i64)
        this.initialize_i10_2(depth - 1i64)
        this.compare_i1_1(depth - 1i64)
        this.resolve_i7_8(depth - 1i64)
        this.process_i7_3(depth - 1i64)
        return "hello world"
    }

    public open func analyze_i10_1(depth: Int64): Float32 {
        if (depth <= 0i64) {
            return 3.140000f32
        }
        let obj7110055 = Clazz_345449()
        obj7110055.resolve_i3_9(depth - 1i64)
        let obj7511584 = Clazz_345436(114514i64, 114514i64)
        obj7511584.calculate_i3_5(depth - 1i64)
        this.process_i7_3(depth - 1i64)
        obj7511584.execute_i3_0(depth - 1i64)
        this.synthesize_i10_3(depth - 1i64)
        obj7511584.resolve_i3_9(depth - 1i64)
        return 3.140000f32
    }

    public open func initialize_i10_2(depth: Int64): Rune {
        if (depth <= 0i64) {
            return Rune(82)
        }
        let v1179072: String = "hello world"
        this.f_O0_560_13431
        this.setValue_i7_7(depth - 1i64)
        this.calculate_i7_1(depth - 1i64)
        this.compare_i1_1(depth - 1i64)
        this.compute_i10_0(depth - 1i64)
        this.checkState_i7_4(depth - 1i64)
        let obj8467113 = Clazz_345449()
        obj8467113.execute_i3_0(depth - 1i64)
        this.evaluate_i7_5(depth - 1i64)
        this.synthesize_i14_2(depth - 1i64)
        this.synthesize_i10_3(depth - 1i64)
        this.calculate_i14_3(depth - 1i64)
        this.handleEvent_i7_2(depth - 1i64)
        obj8467113.execute_i3_0(depth - 1i64)
        this.compute_i7_0(depth - 1i64)
        this.compute_i7_0(depth - 1i64)
        obj8467113.compare_i3_2(depth - 1i64)
        return Rune(82)
    }

    public open func synthesize_i10_3(depth: Int64): Int16 {
        if (depth <= 0i64) {
            return 42i16
        }
        let v11411589: String = "hello world"
        let v865649: Bool = false
        this.f_O0_560_13431
        this.compute_i7_0(depth - 1i64)
        let obj78118109 = Clazz_345449()
        obj78118109.execute_i3_0(depth - 1i64)
        this.serialize_i14_0(depth - 1i64)
        this.buildResult_i1_3(depth - 1i64)
        obj78118109.query_i3_3(depth - 1i64)
        let obj12170122 = Clazz_345436(114514i64, 114514i64)
        obj12170122.query_i3_10(depth - 1i64)
        obj12170122.resolve_i3_1(depth - 1i64)
        obj12170122.execute_i3_0(depth - 1i64)
        obj78118109.buildResult_i3_8(depth - 1i64)
        obj12170122.resolve_i3_1(depth - 1i64)
        obj12170122.resolve_i3_9(depth - 1i64)
        obj12170122.calculate_i3_5(depth - 1i64)
        this.analyze_i10_1(depth - 1i64)
        obj12170122.query_i3_10(depth - 1i64)
        obj12170122.query_i3_3(depth - 1i64)
        obj12170122.resolve_i3_9(depth - 1i64)
        return 42i16
    }

    public open func setValue_i1_0(depth: Int64): Float64 {
        if (depth <= 0i64) {
            return 114.514000f64
        }
        let v8187100: Int64 = 114514i64
        let obj10910757 = Clazz_345436(114514i64, 114514i64)
        obj10910757.resolve_i3_9(depth - 1i64)
        obj10910757.compare_i3_2(depth - 1i64)
        obj10910757.calculate_i3_5(depth - 1i64)
        obj10910757.compare_i3_2(depth - 1i64)
        this.update_i7_10(depth - 1i64)
        obj10910757.compare_i3_2(depth - 1i64)
        obj10910757.execute_i3_0(depth - 1i64)
        this.initialize_i10_2(depth - 1i64)
        obj10910757.compare_i3_2(depth - 1i64)
        let obj86115117 = Clazz_345449()
        obj86115117.compare_i3_2(depth - 1i64)
        obj10910757.convert_i3_6(depth - 1i64)
        obj10910757.execute_i3_0(depth - 1i64)
        this.handleEvent_i7_2(depth - 1i64)
        this.calculate_i14_3(depth - 1i64)
        obj10910757.execute_i3_0(depth - 1i64)
        this.compute_i10_0(depth - 1i64)
        obj86115117.execute_i3_0(depth - 1i64)
        this.calculate_i14_3(depth - 1i64)
        obj10910757.resolve_i3_9(depth - 1i64)
        return 114.514000f64
    }

    public open func compare_i1_1(depth: Int64): Int64 {
        if (depth <= 0i64) {
            return 114514i64
        }
        let v85110109: Bool = false
        let v10265106: String = "hello world"
        this.f_O0_560_13431 = 3.140000f32
        this.synthesize_i10_3(depth - 1i64)
        let obj7283122 = Clazz_345436(114514i64, 114514i64)
        obj7283122.compare_i3_2(depth - 1i64)
        obj7283122.compare_i3_2(depth - 1i64)
        let obj666886 = Clazz_345449()
        obj666886.convert_i3_6(depth - 1i64)
        obj7283122.analyze_i3_4(depth - 1i64)
        obj666886.convert_i3_6(depth - 1i64)
        this.evaluate_i7_5(depth - 1i64)
        this.checkState_i7_4(depth - 1i64)
        obj7283122.buildResult_i3_8(depth - 1i64)
        obj7283122.resolve_i3_9(depth - 1i64)
        obj666886.buildResult_i3_8(depth - 1i64)
        this.initialize_i10_2(depth - 1i64)
        obj666886.convert_i3_6(depth - 1i64)
        return 114514i64
    }

    public open func buildResult_i1_3(depth: Int64): UInt16 {
        if (depth <= 0i64) {
            return 42u16
        }
        let v11399114: Int64 = 114514i64
        this.f_O0_560_13431 = 3.140000f32
        let obj119103118 = Clazz_345449()
        obj119103118.buildResult_i3_8(depth - 1i64)
        obj119103118.query_i3_3(depth - 1i64)
        obj119103118.convert_i3_6(depth - 1i64)
        this.compute_i7_0(depth - 1i64)
        this.transform_i7_6(depth - 1i64)
        let obj10152109 = Clazz_345436(114514i64, 114514i64)
        obj10152109.calculate_i3_5(depth - 1i64)
        this.handleEvent_i7_2(depth - 1i64)
        this.calculate_i7_1(depth - 1i64)
        obj10152109.buildResult_i3_8(depth - 1i64)
        obj10152109.query_i3_10(depth - 1i64)
        this.calculate_i7_1(depth - 1i64)
        this.checkState_i7_4(depth - 1i64)
        this.calculate_i7_1(depth - 1i64)
        this.evaluate_i7_5(depth - 1i64)
        this.synthesize_i10_3(depth - 1i64)
        obj10152109.query_i3_3(depth - 1i64)
        return 42u16
    }

    public static func create_O0(depth: Int64): Int64 {
        if (depth <= 0i64) {
            return 114514i64
        }
        let v8883117: Float64 = 114.514000f64
        let v809765: Float64 = 114.514000f64
        let obj777770 = Clazz_345449()
        obj777770.query_i3_3(depth - 1i64)
        obj777770.compare_i3_2(depth - 1i64)
        let obj109100101 = Clazz_345436(114514i64, 114514i64)
        obj109100101.analyze_i3_4(depth - 1i64)
        obj109100101.query_i3_3(depth - 1i64)
        obj109100101.compare_i3_2(depth - 1i64)
        obj777770.convert_i3_6(depth - 1i64)
        obj109100101.execute_i3_0(depth - 1i64)
        obj109100101.calculate_i3_5(depth - 1i64)
        obj109100101.convert_i3_6(depth - 1i64)
        obj777770.query_i3_3(depth - 1i64)
        obj109100101.query_i3_10(depth - 1i64)
        obj777770.execute_i3_0(depth - 1i64)
        obj109100101.resolve_i3_1(depth - 1i64)
        obj777770.query_i3_3(depth - 1i64)
        obj777770.query_i3_3(depth - 1i64)
        obj777770.buildResult_i3_8(depth - 1i64)
        obj777770.query_i3_3(depth - 1i64)
        obj777770.query_i3_3(depth - 1i64)
        obj109100101.convert_i3_6(depth - 1i64)
        return 114514i64
    }
}

protected func gfunc_818441(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v1025176: Float64 = 114.514000f64
    let obj9957110 = Clazz_345449()
    obj9957110.buildResult_i3_8(depth - 1i64)
    obj9957110.convert_i3_6(depth - 1i64)
    obj9957110.query_i3_3(depth - 1i64)
    let obj1005353 = Clazz_345436(114514i64, 114514i64)
    obj1005353.calculate_i3_5(depth - 1i64)
    obj1005353.query_i3_10(depth - 1i64)
    obj1005353.query_i3_10(depth - 1i64)
    let obj72105114 = Clazz_345428(3.140000f32, Rune(82))
    obj72105114.synthesize_i10_3(depth - 1i64)
    obj72105114.transform_i7_6(depth - 1i64)
}
