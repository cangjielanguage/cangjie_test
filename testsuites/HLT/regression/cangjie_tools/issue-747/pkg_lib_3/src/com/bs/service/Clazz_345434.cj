/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

package corp::pkg_lib_3.com.bs.service

import corp::pkg_macro_1.mfunc_868623
import corp::pkg_macro_1.mfunc_868622
import corp::app_1.com.bs.Clazz_345425
import corp::pkg_lib_1.com.bs.core.Clazz_345467
import corp::app_1.com.bs.data.gfunc_818411

protected open class Clazz_345434 {
    public Clazz_345434() {
    }
    public open func serialize_i14_0(depth: Int64): Float64 {
        if (depth <= 0i64) {
            return 114.514000f64
        }
        let v8567100: Int64 = 114514i64
        let v836881: Bool = true
        this.synthesize_i10_3(depth - 1i64)
        this.compute_i7_0(depth - 1i64)
        return 114.514000f64
    }

    public open func calculate_i14_3(depth: Int64): Unit {
        if (depth <= 0i64) {
            return
        }
        let v65103112: Float64 = 114.514000f64
        this.handleEvent_i7_2(depth - 1i64)
        this.process_i7_3(depth - 1i64)
    }

    public open func compute_i7_0(depth: Int64): Bool {
        if (depth <= 0i64) {
            return false
        }
        let v7177119: String = "hello world"
        let v7788107: Int64 = 114514i64
        this.evaluate_i7_5(depth - 1i64)
        this.setValue_i1_0(depth - 1i64)
        this.initialize_i10_2(depth - 1i64)
        this.resolve_i7_8(depth - 1i64)
        this.update_i7_10(depth - 1i64)
        this.update_i7_10(depth - 1i64)
        this.synthesize_i10_3(depth - 1i64)
        this.initialize_i10_2(depth - 1i64)
        return true
    }

    public open func calculate_i7_1(depth: Int64): Bool {
        if (depth <= 0i64) {
            return false
        }
        let v71111105: Float64 = 114.514000f64
        this.compute_i7_0(depth - 1i64)
        this.compare_i1_1(depth - 1i64)
        this.synthesize_i10_3(depth - 1i64)
        return true
    }

    @mfunc_868623
    public open func handleEvent_i7_2(depth: Int64): Bool {
        if (depth <= 0i64) {
            return false
        }
        let v7110090: Int64 = 114514i64
        this.resolve_i7_8(depth - 1i64)
        this.compute_i10_0(depth - 1i64)
        this.compute_i7_0(depth - 1i64)
        this.evaluate_i7_5(depth - 1i64)
        this.execute_i7_9(depth - 1i64)
        this.setValue_i1_0(depth - 1i64)
        return true
    }

    public open func process_i7_3(depth: Int64): Bool {
        if (depth <= 0i64) {
            return false
        }
        let v1207090: Bool = false
        let v724851: Bool = true
        this.checkState_i7_4(depth - 1i64)
        this.execute_i7_9(depth - 1i64)
        this.resolve_i7_8(depth - 1i64)
        this.calculate_i14_3(depth - 1i64)
        this.initialize_i10_2(depth - 1i64)
        return false
    }

    public open func checkState_i7_4(depth: Int64): Float32 {
        if (depth <= 0i64) {
            return 3.140000f32
        }
        this.setValue_i1_0(depth - 1i64)
        this.serialize_i14_0(depth - 1i64)
        this.update_i7_10(depth - 1i64)
        this.handleEvent_i7_2(depth - 1i64)
        this.serialize_i14_0(depth - 1i64)
        this.setValue_i1_0(depth - 1i64)
        this.process_i7_3(depth - 1i64)
        this.synthesize_i10_3(depth - 1i64)
        this.compare_i1_1(depth - 1i64)
        return 3.140000f32
    }

    public open func evaluate_i7_5(depth: Int64): String {
        if (depth <= 0i64) {
            return "hello world"
        }
        this.resolve_i7_8(depth - 1i64)
        this.analyze_i10_1(depth - 1i64)
        this.process_i7_3(depth - 1i64)
        this.compute_i7_0(depth - 1i64)
        this.execute_i7_9(depth - 1i64)
        this.serialize_i14_0(depth - 1i64)
        this.setValue_i1_0(depth - 1i64)
        this.compute_i7_0(depth - 1i64)
        this.calculate_i7_1(depth - 1i64)
        return "hello world"
    }

    public open func resolve_i7_8(depth: Int64): Bool {
        if (depth <= 0i64) {
            return true
        }
        this.checkState_i7_4(depth - 1i64)
        this.calculate_i14_3(depth - 1i64)
        this.serialize_i14_0(depth - 1i64)
        this.execute_i7_9(depth - 1i64)
        this.execute_i7_9(depth - 1i64)
        this.handleEvent_i7_2(depth - 1i64)
        return false
    }

    public open func execute_i7_9(depth: Int64): Bool {
        if (depth <= 0i64) {
            return true
        }
        this.serialize_i14_0(depth - 1i64)
        this.handleEvent_i7_2(depth - 1i64)
        this.evaluate_i7_5(depth - 1i64)
        this.handleEvent_i7_2(depth - 1i64)
        this.evaluate_i7_5(depth - 1i64)
        return true
    }

    public open func update_i7_10(depth: Int64): Bool {
        if (depth <= 0i64) {
            return false
        }
        let v1198557: Float64 = 114.514000f64
        let v70117112: String = "hello world"
        this.checkState_i7_4(depth - 1i64)
        this.compute_i7_0(depth - 1i64)
        this.checkState_i7_4(depth - 1i64)
        this.setValue_i1_0(depth - 1i64)
        this.execute_i7_9(depth - 1i64)
        this.execute_i7_9(depth - 1i64)
        this.handleEvent_i7_2(depth - 1i64)
        this.calculate_i7_1(depth - 1i64)
        this.calculate_i14_3(depth - 1i64)
        this.initialize_i10_2(depth - 1i64)
        return false
    }

    public open func compute_i10_0(depth: Int64): String {
        if (depth <= 0i64) {
            return "hello world"
        }
        let v7110370: Float64 = 114.514000f64
        this.compute_i7_0(depth - 1i64)
        this.compare_i1_1(depth - 1i64)
        this.setValue_i1_0(depth - 1i64)
        this.calculate_i7_1(depth - 1i64)
        this.serialize_i14_0(depth - 1i64)
        return "hello world"
    }

    public open func analyze_i10_1(depth: Int64): Float32 {
        if (depth <= 0i64) {
            return 3.140000f32
        }
        let v10082118: Float64 = 114.514000f64
        let v908751: String = "hello world"
        this.resolve_i7_8(depth - 1i64)
        this.compute_i10_0(depth - 1i64)
        this.evaluate_i7_5(depth - 1i64)
        this.handleEvent_i7_2(depth - 1i64)
        this.calculate_i7_1(depth - 1i64)
        this.calculate_i14_3(depth - 1i64)
        this.calculate_i14_3(depth - 1i64)
        return 3.140000f32
    }

    @mfunc_868622[42i64]
    public open func initialize_i10_2(depth: Int64): Rune {
        if (depth <= 0i64) {
            return Rune(82)
        }
        let v11889101: Float64 = 114.514000f64
        let v11187108: Float64 = 114.514000f64
        this.checkState_i7_4(depth - 1i64)
        this.update_i7_10(depth - 1i64)
        this.analyze_i10_1(depth - 1i64)
        this.compute_i10_0(depth - 1i64)
        return Rune(82)
    }

    public open func synthesize_i10_3(depth: Int64): Int16 {
        if (depth <= 0i64) {
            return 42i16
        }
        let v788475: String = "hello world"
        this.compute_i7_0(depth - 1i64)
        this.compute_i10_0(depth - 1i64)
        this.handleEvent_i7_2(depth - 1i64)
        this.resolve_i7_8(depth - 1i64)
        this.evaluate_i7_5(depth - 1i64)
        this.compute_i7_0(depth - 1i64)
        return 42i16
    }

    public open func setValue_i1_0(depth: Int64): Float64 {
        if (depth <= 0i64) {
            return 114.514000f64
        }
        let v1149790: Float64 = 114.514000f64
        this.evaluate_i7_5(depth - 1i64)
        this.checkState_i7_4(depth - 1i64)
        this.analyze_i10_1(depth - 1i64)
        this.resolve_i7_8(depth - 1i64)
        this.execute_i7_9(depth - 1i64)
        this.process_i7_3(depth - 1i64)
        this.serialize_i14_0(depth - 1i64)
        this.compute_i7_0(depth - 1i64)
        this.compute_i7_0(depth - 1i64)
        this.process_i7_3(depth - 1i64)
        this.synthesize_i10_3(depth - 1i64)
        return 114.514000f64
    }

    public open func compare_i1_1(depth: Int64): Int64 {
        if (depth <= 0i64) {
            return 114514i64
        }
        let v6770122: Bool = true
        let v11311885: String = "hello world"
        this.resolve_i7_8(depth - 1i64)
        this.evaluate_i7_5(depth - 1i64)
        this.resolve_i7_8(depth - 1i64)
        this.execute_i7_9(depth - 1i64)
        return 114514i64
    }

    public static func create_O6(depth: Int64): Int64 {
        if (depth <= 0i64) {
            return 114514i64
        }
        let v9012199: Bool = false
        let v10698114: Int64 = 114514i64
        return 114514i64
    }
}

internal func gfunc_818477(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    gfunc_818411(depth - 1i64)
    Clazz_345434.create_O6(depth - 1i64)
}

func gfunc_818478(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v805584: Float64 = 114.514000f64
    let v1127852: Bool = false
    gfunc_818411(depth - 1i64)
    gfunc_818474(depth - 1i64)
}
