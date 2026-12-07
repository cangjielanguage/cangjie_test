/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

package corp::pkg_tf_0

import std.collection.*
import corp::pkg_lib_3.com.bs.service.gfunc_818476
import corp::app_1.com.bs.data.gfunc_818412
import corp::pkg_lib_3.com.bs.domain.gfunc_818488
import corp::pkg_lib_1.com.bs.gfunc_818435
import corp::pkg_lib_0.com.bs.service.gfunc_818418

var __trace: StringBuilder = StringBuilder()

public interface I0<T0> {
    func query_i0_0(input: Int32, data: String, value: UInt32): Int64

    func merge_i0_1(input: Int16): T0

    func setValue_i0_2(): Int8

    func initialize_i0_3(input: T0): Rune

    func resolve_i0_4(input: Int32): Int8

    func fetch_i0_5(input: Int32, data: Int8): Unit

    public static func fetch_i0_6(): Int16 {
        __trace.append("[I0.fetch_i0_6]")
        1i16
    }

    func transform_i0_7(input: Float32): T0

    func checkState_i0_8(): T0

    func filter_i0_9(input: Int32, data: T0): T0

    public static func fetch_i0_10(): Bool {
        __trace.append("[I0.fetch_i0_10]")
        true
    }
}

public interface I1<T0> {
    func setValue_i1_0(): T0

    func compare_i1_1(input: Int16): Array<Int64>

    public static func resolve_i1_2(): Float64 {
        __trace.append("[I1.resolve_i1_2]")
        114.514000f64
    }

    func buildResult_i1_3(input: Bool, data: T0, value: Unit): UInt16
}

public interface I2<T0, T1> {
    public static func buildResult_i2_0(): Int8 {
        __trace.append("[I2.buildResult_i2_0]")
        1i8
    }

    func setValue_i2_1(input: T0, data: Float64): T0

    func buildResult_i2_2(input: Int32, data: UInt64, value: Int32): T1

    func query_i2_3(input: String): Float64
}

public interface I3<T0> {
    func execute_i3_0(input: Rune): Array<Int64>

    func resolve_i3_1(input: Int32, data: T0): Int64

    func compare_i3_2(input: String, data: Int8): Int64

    func query_i3_3(): UInt16

    func analyze_i3_4(input: Float32): String

    func calculate_i3_5(input: Rune): UInt32

    func convert_i3_6(input: Int32): T0

    public static func resolve_i3_7(): Int16 {
        __trace.append("[I3.resolve_i3_7]")
        1i16
    }

    func buildResult_i3_8(input: Int32, data: T0): T0

    func resolve_i3_9(input: Int8, data: UInt16): Int64

    func query_i3_10(input: T0): T0
}

public interface I4<T0, T1> <: I10<Rune, String> {
    func convert_i4_0(input: T0, data: UInt32, value: T0): UInt32 {
        __trace.append("[I4.convert_i4_0]")
        1u32
    }

    func checkState_i4_1(input: UInt16, data: T1): Int64

    func compare_i4_2(input: UInt64, data: String): Int32

    func handleEvent_i4_3(): T0

    public static func evaluate_i4_4(): Bool {
        __trace.append("[I4.evaluate_i4_4]")
        true
    }

    func compute_i4_5(input: String, data: Float64, value: Array<Int64>): T0

    func compare_i4_6(input: UInt32, data: Float32): T1

    func serialize_i4_7(input: String, data: Float64, value: T0): UInt64

    func filter_i4_8(input: Int64): T1
}

public interface I5<T0> {
    func compare_i5_0(input: T0, data: Bool, value: T0): Bool

    func merge_i5_1(input: T0, data: Array<Int64>, value: T0): T0

    func process_i5_2(): UInt16

    func query_i5_3(input: Unit, data: Float32): T0

    func fetch_i5_4(input: T0, data: Int8): Int64 {
        __trace.append("[I5.fetch_i5_4]")
        1i64
    }

    public static func update_i5_5(): Unit {
        __trace.append("[I5.update_i5_5]")
        return
    }
}

public interface I6<T0> {
    func update_i6_0(): Array<Int64>

    public static func resolve_i6_1(): Float32 {
        __trace.append("[I6.resolve_i6_1]")
        114.514000f32
    }

    func getValue_i6_2(input: Rune): Float64

    func analyze_i6_3(input: T0, data: T0): Int32 {
        __trace.append("[I6.analyze_i6_3]")
        1i32
    }

    func getValue_i6_4(): T0

    public static func filter_i6_5(): Unit {
        __trace.append("[I6.filter_i6_5]")
        return
    }

    func serialize_i6_6(input: T0, data: T0): Array<Int64>
}

public interface I7<T0> <: I10<Rune, String> {
    func compute_i7_0(input: Int8, data: UInt8): Bool

    func calculate_i7_1(input: Unit): T0

    func handleEvent_i7_2(): T0

    func process_i7_3(input: Rune, data: T0): T0

    func checkState_i7_4(input: T0, data: Int16): Float32 {
        __trace.append("[I7.checkState_i7_4]")
        114.514000f32
    }

    func evaluate_i7_5(input: Int32, data: String, value: Array<Int64>): String

    func transform_i7_6(input: Array<Int64>, data: T0): T0

    func setValue_i7_7(input: Int16): Int16

    func resolve_i7_8(input: UInt8): T0

    func execute_i7_9(): T0

    func update_i7_10(input: Bool): T0
}

public interface I8<T0> <: I10<Rune, String> {
    func validate_i8_0(input: Int16, data: T0, value: T0): Bool

    func update_i8_1(input: Int32, data: Int32): T0

    public static func serialize_i8_2(): Float32 {
        __trace.append("[I8.serialize_i8_2]")
        114.514000f32
    }

    func handleEvent_i8_3(input: Int64, data: UInt32): T0
}

public interface I9<T0> <: I7<Bool> {
    func process_i9_0(): T0

    public static func process_i9_1(): Unit {
        __trace.append("[I9.process_i9_1]")
        return
    }

    func update_i9_2(): T0

    func compare_i9_3(input: T0, data: Array<Int64>): T0

    func process_i9_4(input: Array<Int64>): UInt8

    func getValue_i9_5(input: T0, data: Int8, value: T0): T0

    func calculate_i9_6(input: UInt32, data: UInt8): T0

    public static func transform_i9_7(): Array<Int64> {
        __trace.append("[I9.transform_i9_7]")
        Array<Int64>()
    }

    public static func convert_i9_8(): UInt32 {
        __trace.append("[I9.convert_i9_8]")
        1u32
    }
}

public sealed interface I10<T0, T1> {
    func compute_i10_0(input: Array<Int64>, data: T1, value: Float32): T1

    func analyze_i10_1(input: Array<Int64>): Float32

    func initialize_i10_2(input: UInt32, data: T0, value: Rune): T0

    func synthesize_i10_3(): Int16
}

public interface I11<T0, T1> {
    func merge_i11_0(): UInt8

    public static func analyze_i11_1(): Int16 {
        __trace.append("[I11.analyze_i11_1]")
        1i16
    }

    func execute_i11_2(input: Int32, data: Float32): T0

    public static func transform_i11_3(): UInt32 {
        __trace.append("[I11.transform_i11_3]")
        1u32
    }

    func initialize_i11_4(input: UInt64, data: T1): Int16 {
        __trace.append("[I11.initialize_i11_4]")
        1i16
    }

    func convert_i11_5(input: Int32, data: Int32): T0
}

public interface I12<T0> <: I7<Bool> {
    func handleEvent_i12_0(input: Bool, data: Rune, value: T0): UInt8

    func query_i12_1(): T0

    func serialize_i12_2(input: String, data: T0, value: UInt64): T0

    func convert_i12_3(input: T0, data: UInt8, value: Int64): T0

    func buildResult_i12_4(): Int8

    public static func setValue_i12_5(): UInt8 {
        __trace.append("[I12.setValue_i12_5]")
        1u8
    }

    func getValue_i12_6(input: Int16, data: UInt16, value: T0): T0

    public static func filter_i12_7(): String {
        __trace.append("[I12.filter_i12_7]")
        "hello"
    }

    func synthesize_i12_8(): T0

    func convert_i12_9(input: Bool, data: Array<Int64>, value: Int32): UInt8 {
        __trace.append("[I12.convert_i12_9]")
        1u8
    }

    func serialize_i12_10(input: T0, data: String): String
}

public interface I13<T0, T1> {
    public static func transform_i13_0(): Array<Int64> {
        __trace.append("[I13.transform_i13_0]")
        Array<Int64>()
    }

    func buildResult_i13_1(input: Bool, data: UInt64, value: Array<Int64>): UInt64

    func evaluate_i13_2(): T0

    func resolve_i13_3(): UInt16

    public static func execute_i13_4(): Int16 {
        __trace.append("[I13.execute_i13_4]")
        1i16
    }

    public static func handleEvent_i13_5(): Int32 {
        __trace.append("[I13.handleEvent_i13_5]")
        1i32
    }

    func synthesize_i13_6(): T0

    func resolve_i13_7(): String

    func compute_i13_8(input: T1, data: Int8): UInt8

    func finalize_i13_9(input: T0): T1
}

public interface I14<T0, T1> {
    func serialize_i14_0(input: Bool): Float64

    public static func initialize_i14_1(): UInt32 {
        __trace.append("[I14.initialize_i14_1]")
        1u32
    }

    func synthesize_i14_2(): UInt8 {
        __trace.append("[I14.synthesize_i14_2]")
        1u8
    }

    func calculate_i14_3(input: T1, data: UInt64, value: Bool): T1

    public static func fetch_i14_4(): UInt32 {
        __trace.append("[I14.fetch_i14_4]")
        1u32
    }
}

public abstract class A0 <: O3 {
    let f_A0_553_507425: Float64 = 114.514000f64

    var f_A0_554_127992: String = "hello"

    var f_A0_555_598233: UInt16 = 1u16
}

public abstract class A1 <: O3 {
    var f_A1_556_422554: Float32 = 114.514000f32

    let f_A1_557_999857: Float32 = 114.514000f32
}

public abstract class A2 <: O4 {
    var f_A2_558_265286: Int16 = 1i16

    var f_A2_559_485247: Int32 = 1i32
}

public open class O0 <: I14<Int64, Unit> & I7<Bool> & I1<Float64> {
    var f_O0_560_13431: Float32 = 114.514000f32

    var f_O0_561_666595: Rune = r'a'

    public open func serialize_i14_0(input: Bool): Float64 {
        __trace.append("[O0.serialize_i14_0]")
        114.514000f64
    }

    public open override func synthesize_i14_2(): UInt8 {
        __trace.append("[O0.synthesize_i14_2]")
        1u8
    }

    public open func calculate_i14_3(input: Unit, data: UInt64, value: Bool): Unit {
        __trace.append("[O0.calculate_i14_3]")
        return
    }

    public open func compute_i7_0(input: Int8, data: UInt8): Bool {
        __trace.append("[O0.compute_i7_0]")
        true
    }

    public open func calculate_i7_1(input: Unit): Bool {
        __trace.append("[O0.calculate_i7_1]")
        true
    }

    public open func handleEvent_i7_2(): Bool {
        __trace.append("[O0.handleEvent_i7_2]")
        true
    }

    public open func process_i7_3(input: Rune, data: Bool): Bool {
        __trace.append("[O0.process_i7_3]")
        true
    }

    public open override func checkState_i7_4(input: Bool, data: Int16): Float32 {
        __trace.append("[O0.checkState_i7_4]")
        114.514000f32
    }

    public open func evaluate_i7_5(input: Int32, data: String, value: Array<Int64>): String {
        __trace.append("[O0.evaluate_i7_5]")
        "hello"
    }

    public open func transform_i7_6(input: Array<Int64>, data: Bool): Bool {
        __trace.append("[O0.transform_i7_6]")
        true
    }

    public open func setValue_i7_7(input: Int16): Int16 {
        __trace.append("[O0.setValue_i7_7]")
        1i16
    }

    public open func resolve_i7_8(input: UInt8): Bool {
        __trace.append("[O0.resolve_i7_8]")
        true
    }

    public open func execute_i7_9(): Bool {
        __trace.append("[O0.execute_i7_9]")
        true
    }

    public open func update_i7_10(input: Bool): Bool {
        __trace.append("[O0.update_i7_10]")
        true
    }

    public open func compute_i10_0(input: Array<Int64>, data: String, value: Float32): String {
        __trace.append("[O0.compute_i10_0]")
        "hello"
    }

    public open func analyze_i10_1(input: Array<Int64>): Float32 {
        __trace.append("[O0.analyze_i10_1]")
        114.514000f32
    }

    public open func initialize_i10_2(input: UInt32, data: Rune, value: Rune): Rune {
        __trace.append("[O0.initialize_i10_2]")
        r'a'
    }

    public open func synthesize_i10_3(): Int16 {
        __trace.append("[O0.synthesize_i10_3]")
        1i16
    }

    public open func setValue_i1_0(): Float64 {
        __trace.append("[O0.setValue_i1_0]")
        114.514000f64
    }

    public open func compare_i1_1(input: Int16): Array<Int64> {
        __trace.append("[O0.compare_i1_1]")
        Array<Int64>()
    }

    public open func buildResult_i1_3(input: Bool, data: Float64, value: Unit): UInt16 {
        __trace.append("[O0.buildResult_i1_3]")
        1u16
    }

    public static func create_O0(): O0 {
        __trace.append("[O0.create_O0]")
        O0()
    }

    static var COUNT_O0: Int64 = 0i64
}

public open class O1 <: O7 {
    let f_O1_562_50847: Rune = r'a'

    public prop p_78_7280: Bool {
        get() {
            true
        }
    }
}

public open class O2 <: O3 {
    var f_O2_563_664530: UInt16 = 1u16

    var f_O2_564_773934: UInt8 = 1u8

    public open override func initialize_i10_2(input: UInt32, data: Rune, value: Rune): Rune {
        __trace.append("[O2.initialize_i10_2]")
        r'a'
    }

    public open override func getValue_i6_2(input: Rune): Float64 {
        __trace.append("[O2.getValue_i6_2]")
        return super.getValue_i6_2(r'a')
    }

    public open override func analyze_i6_3(input: Unit, data: Unit): Int32 {
        __trace.append("[O2.analyze_i6_3]")
        return super.analyze_i6_3((), ())
    }

    public open override func getValue_i6_4(): Unit {
        __trace.append("[O2.getValue_i6_4]")
        return
    }

    public open override func serialize_i6_6(input: Unit, data: Unit): Array<Int64> {
        __trace.append("[O2.serialize_i6_6]")
        Array<Int64>()
    }

    public init() {
    }
}

public open class O3 <: I10<Rune, String> & I6<Unit> {
    public prop p_79_2392: UInt16 {
        get() {
            1u16
        }
    }

    public open func compute_i10_0(input: Array<Int64>, data: String, value: Float32): String {
        __trace.append("[O3.compute_i10_0]")
        "hello"
    }

    public open func analyze_i10_1(input: Array<Int64>): Float32 {
        __trace.append("[O3.analyze_i10_1]")
        114.514000f32
    }

    public open func initialize_i10_2(input: UInt32, data: Rune, value: Rune): Rune {
        __trace.append("[O3.initialize_i10_2]")
        r'a'
    }

    public open func synthesize_i10_3(): Int16 {
        __trace.append("[O3.synthesize_i10_3]")
        1i16
    }

    public open func update_i6_0(): Array<Int64> {
        __trace.append("[O3.update_i6_0]")
        Array<Int64>()
    }

    public open func getValue_i6_2(input: Rune): Float64 {
        __trace.append("[O3.getValue_i6_2]")
        114.514000f64
    }

    public open override func analyze_i6_3(input: Unit, data: Unit): Int32 {
        __trace.append("[O3.analyze_i6_3]")
        1i32
    }

    public open func getValue_i6_4(): Unit {
        __trace.append("[O3.getValue_i6_4]")
        return
    }

    public open func serialize_i6_6(input: Unit, data: Unit): Array<Int64> {
        __trace.append("[O3.serialize_i6_6]")
        Array<Int64>()
    }

    public static func create_O3(): O3 {
        __trace.append("[O3.create_O3]")
        O3()
    }

    static var COUNT_O3: Int64 = 0i64
}

public open class O4 <: O7 {
    let f_O4_565_670999: Float64 = 114.514000f64

    let f_O4_566_325462: UInt8 = 1u8

    var f_O4_567_114704: String = "hello"
}

public open class O5 <: I5<String> & I3<Array<Int64>> {
    var f_O5_568_850843: Int32 = 1i32

    let f_O5_569_409970: Int16 = 1i16

    public mut prop p_80_4163: UInt64 {
        get() {
            1u64
        }
        set(v) {
            0
        }
    }

    public open func compare_i5_0(input: String, data: Bool, value: String): Bool {
        __trace.append("[O5.compare_i5_0]")
        true
    }

    public open func merge_i5_1(input: String, data: Array<Int64>, value: String): String {
        __trace.append("[O5.merge_i5_1]")
        "hello"
    }

    public open func process_i5_2(): UInt16 {
        __trace.append("[O5.process_i5_2]")
        1u16
    }

    public open func query_i5_3(input: Unit, data: Float32): String {
        __trace.append("[O5.query_i5_3]")
        "hello"
    }

    public open override func fetch_i5_4(input: String, data: Int8): Int64 {
        __trace.append("[O5.fetch_i5_4]")
        1i64
    }

    public open func execute_i3_0(input: Rune): Array<Int64> {
        __trace.append("[O5.execute_i3_0]")
        Array<Int64>()
    }

    public open func resolve_i3_1(input: Int32, data: Array<Int64>): Int64 {
        __trace.append("[O5.resolve_i3_1]")
        1i64
    }

    public open func compare_i3_2(input: String, data: Int8): Int64 {
        __trace.append("[O5.compare_i3_2]")
        1i64
    }

    public open func query_i3_3(): UInt16 {
        __trace.append("[O5.query_i3_3]")
        1u16
    }

    public open func analyze_i3_4(input: Float32): String {
        __trace.append("[O5.analyze_i3_4]")
        "hello"
    }

    public open func calculate_i3_5(input: Rune): UInt32 {
        __trace.append("[O5.calculate_i3_5]")
        1u32
    }

    public open func convert_i3_6(input: Int32): Array<Int64> {
        __trace.append("[O5.convert_i3_6]")
        Array<Int64>()
    }

    public open func buildResult_i3_8(input: Int32, data: Array<Int64>): Array<Int64> {
        __trace.append("[O5.buildResult_i3_8]")
        Array<Int64>()
    }

    public open func resolve_i3_9(input: Int8, data: UInt16): Int64 {
        __trace.append("[O5.resolve_i3_9]")
        1i64
    }

    public open func query_i3_10(input: Array<Int64>): Array<Int64> {
        __trace.append("[O5.query_i3_10]")
        Array<Int64>()
    }
}

public open class O6 <: O0 {
    var f_O6_570_223418: Int64 = 1i64

    var f_O6_571_5146: Int64 = 1i64

    public open override func serialize_i14_0(input: Bool): Float64 {
        __trace.append("[O6.serialize_i14_0]")
        return super.serialize_i14_0(true)
    }

    public open override func calculate_i14_3(input: Unit, data: UInt64, value: Bool): Unit {
        __trace.append("[O6.calculate_i14_3]")
        super.calculate_i14_3((), 1u64, true)
    }

    public open override func compute_i7_0(input: Int8, data: UInt8): Bool {
        __trace.append("[O6.compute_i7_0]")
        true
    }

    public open override func calculate_i7_1(input: Unit): Bool {
        __trace.append("[O6.calculate_i7_1]")
        return super.calculate_i7_1(())
    }

    public open override func handleEvent_i7_2(): Bool {
        __trace.append("[O6.handleEvent_i7_2]")
        true
    }

    public open override func process_i7_3(input: Rune, data: Bool): Bool {
        __trace.append("[O6.process_i7_3]")
        true
    }

    public open override func checkState_i7_4(input: Bool, data: Int16): Float32 {
        __trace.append("[O6.checkState_i7_4]")
        114.514000f32
    }

    public open override func evaluate_i7_5(input: Int32, data: String, value: Array<Int64>): String {
        __trace.append("[O6.evaluate_i7_5]")
        "hello"
    }

    public open override func resolve_i7_8(input: UInt8): Bool {
        __trace.append("[O6.resolve_i7_8]")
        return super.resolve_i7_8(1u8)
    }

    public open override func execute_i7_9(): Bool {
        __trace.append("[O6.execute_i7_9]")
        true
    }

    public open override func update_i7_10(input: Bool): Bool {
        __trace.append("[O6.update_i7_10]")
        true
    }

    public open override func compute_i10_0(input: Array<Int64>, data: String, value: Float32): String {
        __trace.append("[O6.compute_i10_0]")
        return super.compute_i10_0(Array<Int64>(), "hello", 114.514000f32)
    }

    public open override func analyze_i10_1(input: Array<Int64>): Float32 {
        __trace.append("[O6.analyze_i10_1]")
        114.514000f32
    }

    public open override func initialize_i10_2(input: UInt32, data: Rune, value: Rune): Rune {
        __trace.append("[O6.initialize_i10_2]")
        return super.initialize_i10_2(1u32, r'a', r'a')
    }

    public open override func synthesize_i10_3(): Int16 {
        __trace.append("[O6.synthesize_i10_3]")
        return super.synthesize_i10_3()
    }

    public open override func setValue_i1_0(): Float64 {
        __trace.append("[O6.setValue_i1_0]")
        114.514000f64
    }

    public open override func compare_i1_1(input: Int16): Array<Int64> {
        __trace.append("[O6.compare_i1_1]")
        return super.compare_i1_1(1i16)
    }

    public static func create_O6(): O6 {
        __trace.append("[O6.create_O6]")
        O6()
    }

    static var COUNT_O6: Int64 = 0i64

    public init() {
    }
}

public open class O7 <: O2 {
    var f_O7_572_501304: Int64 = 1i64

    public open override func initialize_i10_2(input: UInt32, data: Rune, value: Rune): Rune {
        __trace.append("[O7.initialize_i10_2]")
        r'a'
    }

    public open override func getValue_i6_4(): Unit {
        __trace.append("[O7.getValue_i6_4]")
        return
    }

    public open override func serialize_i6_6(input: Unit, data: Unit): Array<Int64> {
        __trace.append("[O7.serialize_i6_6]")
        Array<Int64>()
    }

    public init() {
    }
}

public open class O8 <: I3<Array<Int64>> {
    var f_O8_573_778605: Int64 = 1i64

    var f_O8_574_325118: Int64 = 1i64

    public open func execute_i3_0(input: Rune): Array<Int64> {
        __trace.append("[O8.execute_i3_0]")
        Array<Int64>()
    }

    public open func resolve_i3_1(input: Int32, data: Array<Int64>): Int64 {
        __trace.append("[O8.resolve_i3_1]")
        1i64
    }

    public open func compare_i3_2(input: String, data: Int8): Int64 {
        __trace.append("[O8.compare_i3_2]")
        1i64
    }

    public open func query_i3_3(): UInt16 {
        __trace.append("[O8.query_i3_3]")
        1u16
    }

    public open func analyze_i3_4(input: Float32): String {
        __trace.append("[O8.analyze_i3_4]")
        "hello"
    }

    public open func calculate_i3_5(input: Rune): UInt32 {
        __trace.append("[O8.calculate_i3_5]")
        1u32
    }

    public open func convert_i3_6(input: Int32): Array<Int64> {
        __trace.append("[O8.convert_i3_6]")
        Array<Int64>()
    }

    public open func buildResult_i3_8(input: Int32, data: Array<Int64>): Array<Int64> {
        __trace.append("[O8.buildResult_i3_8]")
        Array<Int64>()
    }

    public open func resolve_i3_9(input: Int8, data: UInt16): Int64 {
        __trace.append("[O8.resolve_i3_9]")
        1i64
    }

    public open func query_i3_10(input: Array<Int64>): Array<Int64> {
        __trace.append("[O8.query_i3_10]")
        Array<Int64>()
    }

    public init() {
    }
}

public open class O9 <: I12<UInt16> & I6<Unit> {
    var f_O9_575_637831: Int8 = 1i8

    public mut prop p_81_5756: UInt32 {
        get() {
            1u32
        }
        set(v) {
            0
        }
    }

    public open func handleEvent_i12_0(input: Bool, data: Rune, value: UInt16): UInt8 {
        __trace.append("[O9.handleEvent_i12_0]")
        1u8
    }

    public open func query_i12_1(): UInt16 {
        __trace.append("[O9.query_i12_1]")
        1u16
    }

    public open func serialize_i12_2(input: String, data: UInt16, value: UInt64): UInt16 {
        __trace.append("[O9.serialize_i12_2]")
        1u16
    }

    public open func convert_i12_3(input: UInt16, data: UInt8, value: Int64): UInt16 {
        __trace.append("[O9.convert_i12_3]")
        1u16
    }

    public open func buildResult_i12_4(): Int8 {
        __trace.append("[O9.buildResult_i12_4]")
        1i8
    }

    public open func getValue_i12_6(input: Int16, data: UInt16, value: UInt16): UInt16 {
        __trace.append("[O9.getValue_i12_6]")
        1u16
    }

    public open func synthesize_i12_8(): UInt16 {
        __trace.append("[O9.synthesize_i12_8]")
        1u16
    }

    public open override func convert_i12_9(input: Bool, data: Array<Int64>, value: Int32): UInt8 {
        __trace.append("[O9.convert_i12_9]")
        1u8
    }

    public open func serialize_i12_10(input: UInt16, data: String): String {
        __trace.append("[O9.serialize_i12_10]")
        "hello"
    }

    public open func compute_i7_0(input: Int8, data: UInt8): Bool {
        __trace.append("[O9.compute_i7_0]")
        true
    }

    public open func calculate_i7_1(input: Unit): Bool {
        __trace.append("[O9.calculate_i7_1]")
        true
    }

    public open func handleEvent_i7_2(): Bool {
        __trace.append("[O9.handleEvent_i7_2]")
        true
    }

    public open func process_i7_3(input: Rune, data: Bool): Bool {
        __trace.append("[O9.process_i7_3]")
        true
    }

    public open override func checkState_i7_4(input: Bool, data: Int16): Float32 {
        __trace.append("[O9.checkState_i7_4]")
        114.514000f32
    }

    public open func evaluate_i7_5(input: Int32, data: String, value: Array<Int64>): String {
        __trace.append("[O9.evaluate_i7_5]")
        "hello"
    }

    public open func transform_i7_6(input: Array<Int64>, data: Bool): Bool {
        __trace.append("[O9.transform_i7_6]")
        true
    }

    public open func setValue_i7_7(input: Int16): Int16 {
        __trace.append("[O9.setValue_i7_7]")
        1i16
    }

    public open func resolve_i7_8(input: UInt8): Bool {
        __trace.append("[O9.resolve_i7_8]")
        true
    }

    public open func execute_i7_9(): Bool {
        __trace.append("[O9.execute_i7_9]")
        true
    }

    public open func update_i7_10(input: Bool): Bool {
        __trace.append("[O9.update_i7_10]")
        true
    }

    public open func compute_i10_0(input: Array<Int64>, data: String, value: Float32): String {
        __trace.append("[O9.compute_i10_0]")
        "hello"
    }

    public open func analyze_i10_1(input: Array<Int64>): Float32 {
        __trace.append("[O9.analyze_i10_1]")
        114.514000f32
    }

    public open func initialize_i10_2(input: UInt32, data: Rune, value: Rune): Rune {
        __trace.append("[O9.initialize_i10_2]")
        r'a'
    }

    public open func synthesize_i10_3(): Int16 {
        __trace.append("[O9.synthesize_i10_3]")
        1i16
    }

    public open func update_i6_0(): Array<Int64> {
        __trace.append("[O9.update_i6_0]")
        Array<Int64>()
    }

    public open func getValue_i6_2(input: Rune): Float64 {
        __trace.append("[O9.getValue_i6_2]")
        114.514000f64
    }

    public open override func analyze_i6_3(input: Unit, data: Unit): Int32 {
        __trace.append("[O9.analyze_i6_3]")
        1i32
    }

    public open func getValue_i6_4(): Unit {
        __trace.append("[O9.getValue_i6_4]")
        return
    }

    public open func serialize_i6_6(input: Unit, data: Unit): Array<Int64> {
        __trace.append("[O9.serialize_i6_6]")
        Array<Int64>()
    }

    public init() {
    }
}

public class C0 <: I3<Array<Int64>> & I6<Unit> {
    var f_C0_576_367396: Int64 = 1i64

    var f_C0_577_481320: Float32 = 114.514000f32

    public func execute_i3_0(input: Rune): Array<Int64> {
        __trace.append("[C0.execute_i3_0]")
        Array<Int64>()
    }

    public func resolve_i3_1(input: Int32, data: Array<Int64>): Int64 {
        __trace.append("[C0.resolve_i3_1]")
        1i64
    }

    public func compare_i3_2(input: String, data: Int8): Int64 {
        __trace.append("[C0.compare_i3_2]")
        1i64
    }

    public func query_i3_3(): UInt16 {
        __trace.append("[C0.query_i3_3]")
        1u16
    }

    public func analyze_i3_4(input: Float32): String {
        __trace.append("[C0.analyze_i3_4]")
        "hello"
    }

    public func calculate_i3_5(input: Rune): UInt32 {
        __trace.append("[C0.calculate_i3_5]")
        1u32
    }

    public func convert_i3_6(input: Int32): Array<Int64> {
        __trace.append("[C0.convert_i3_6]")
        Array<Int64>()
    }

    public func buildResult_i3_8(input: Int32, data: Array<Int64>): Array<Int64> {
        __trace.append("[C0.buildResult_i3_8]")
        Array<Int64>()
    }

    public func resolve_i3_9(input: Int8, data: UInt16): Int64 {
        __trace.append("[C0.resolve_i3_9]")
        1i64
    }

    public func query_i3_10(input: Array<Int64>): Array<Int64> {
        __trace.append("[C0.query_i3_10]")
        Array<Int64>()
    }

    public func update_i6_0(): Array<Int64> {
        __trace.append("[C0.update_i6_0]")
        Array<Int64>()
    }

    public func getValue_i6_2(input: Rune): Float64 {
        __trace.append("[C0.getValue_i6_2]")
        114.514000f64
    }

    public override func analyze_i6_3(input: Unit, data: Unit): Int32 {
        __trace.append("[C0.analyze_i6_3]")
        1i32
    }

    public func getValue_i6_4(): Unit {
        __trace.append("[C0.getValue_i6_4]")
        return
    }

    public func serialize_i6_6(input: Unit, data: Unit): Array<Int64> {
        __trace.append("[C0.serialize_i6_6]")
        Array<Int64>()
    }
}

public class C1<T0> <: O1 {
    var f_C1_578_627278: Int64 = 1i64

    var f_C1_579_595828: Int8 = 1i8
}

public class C2 <: A1 {
    let f_C2_580_166213: Int64 = 1i64

    public mut prop p_82_239: UInt64 {
        get() {
            1u64
        }
        set(v) {
            0
        }
    }

    public static func create_C2(): C2 {
        __trace.append("[C2.create_C2]")
        C2()
    }
}

public class C3 <: A0 {
    var f_C3_581_781417: UInt8 = 1u8

    var f_C3_582_285597: Rune = r'a'

    let f_C3_583_704217: Int32 = 1i32

    public prop p_83_1691: UInt16 {
        get() {
            1u16
        }
    }

    public static func create_C3(): C3 {
        __trace.append("[C3.create_C3]")
        C3()
    }

    public init() {
    }
}

public class C4 <: O8 {
    var f_C4_584_264338: Int8 = 1i8

    var f_C4_585_992966: UInt16 = 1u16

    public override func compare_i3_2(input: String, data: Int8): Int64 {
        __trace.append("[C4.compare_i3_2]")
        1i64
    }

    public override func query_i3_3(): UInt16 {
        __trace.append("[C4.query_i3_3]")
        return super.query_i3_3()
    }

    public override func analyze_i3_4(input: Float32): String {
        __trace.append("[C4.analyze_i3_4]")
        "hello"
    }

    public override func convert_i3_6(input: Int32): Array<Int64> {
        __trace.append("[C4.convert_i3_6]")
        return super.convert_i3_6(1i32)
    }

    public override func resolve_i3_9(input: Int8, data: UInt16): Int64 {
        __trace.append("[C4.resolve_i3_9]")
        1i64
    }
}

public class C5<T0> <: O3 {
    var f_C5_586_135526: Int8 = 1i8

    var f_C5_587_114484: Bool = true

    public override func compute_i10_0(input: Array<Int64>, data: String, value: Float32): String {
        __trace.append("[C5.compute_i10_0]")
        "hello"
    }

    public override func synthesize_i10_3(): Int16 {
        __trace.append("[C5.synthesize_i10_3]")
        1i16
    }

    public override func update_i6_0(): Array<Int64> {
        __trace.append("[C5.update_i6_0]")
        Array<Int64>()
    }

    public override func getValue_i6_2(input: Rune): Float64 {
        __trace.append("[C5.getValue_i6_2]")
        114.514000f64
    }

    public override func analyze_i6_3(input: Unit, data: Unit): Int32 {
        __trace.append("[C5.analyze_i6_3]")
        1i32
    }

    public override func serialize_i6_6(input: Unit, data: Unit): Array<Int64> {
        __trace.append("[C5.serialize_i6_6]")
        return super.serialize_i6_6((), ())
    }
}

public class C6<T0, T1> <: A0 {
    var f_C6_588_996837: UInt16 = 1u16

    public prop p_84_4960: Int8 {
        get() {
            1i8
        }
    }
}

public class C7<T0> <: O5 {
    var f_C7_589_574927: Bool = true

    let f_C7_590_291086: Float32 = 114.514000f32

    var f_C7_591_729268: Float32 = 114.514000f32

    public override func compare_i5_0(input: String, data: Bool, value: String): Bool {
        __trace.append("[C7.compare_i5_0]")
        true
    }

    public override func query_i5_3(input: Unit, data: Float32): String {
        __trace.append("[C7.query_i5_3]")
        return super.query_i5_3((), 114.514000f32)
    }

    public override func compare_i3_2(input: String, data: Int8): Int64 {
        __trace.append("[C7.compare_i3_2]")
        return super.compare_i3_2("hello", 1i8)
    }

    public override func calculate_i3_5(input: Rune): UInt32 {
        __trace.append("[C7.calculate_i3_5]")
        1u32
    }

    public override func buildResult_i3_8(input: Int32, data: Array<Int64>): Array<Int64> {
        __trace.append("[C7.buildResult_i3_8]")
        Array<Int64>()
    }

    public override func resolve_i3_9(input: Int8, data: UInt16): Int64 {
        __trace.append("[C7.resolve_i3_9]")
        return super.resolve_i3_9(1i8, 1u16)
    }

    public override func query_i3_10(input: Array<Int64>): Array<Int64> {
        __trace.append("[C7.query_i3_10]")
        Array<Int64>()
    }
}

public class C8 <: A1 {
    var f_C8_592_283263: Float64 = 114.514000f64
}

public class C9<T0, T1> <: O6 {
    public override func calculate_i7_1(input: Unit): Bool {
        __trace.append("[C9.calculate_i7_1]")
        true
    }

    public override func checkState_i7_4(input: Bool, data: Int16): Float32 {
        __trace.append("[C9.checkState_i7_4]")
        114.514000f32
    }

    public override func evaluate_i7_5(input: Int32, data: String, value: Array<Int64>): String {
        __trace.append("[C9.evaluate_i7_5]")
        "hello"
    }

    public override func resolve_i7_8(input: UInt8): Bool {
        __trace.append("[C9.resolve_i7_8]")
        true
    }

    public override func execute_i7_9(): Bool {
        __trace.append("[C9.execute_i7_9]")
        true
    }

    public override func analyze_i10_1(input: Array<Int64>): Float32 {
        __trace.append("[C9.analyze_i10_1]")
        return super.analyze_i10_1(Array<Int64>())
    }

    public override func initialize_i10_2(input: UInt32, data: Rune, value: Rune): Rune {
        __trace.append("[C9.initialize_i10_2]")
        return super.initialize_i10_2(1u32, r'a', r'a')
    }

    public override func setValue_i1_0(): Float64 {
        __trace.append("[C9.setValue_i1_0]")
        114.514000f64
    }

    public override func compare_i1_1(input: Int16): Array<Int64> {
        __trace.append("[C9.compare_i1_1]")
        return super.compare_i1_1(1i16)
    }

    public init() {
    }
}

public class C10<T0, T1> <: O5 {
    var f_C10_593_532554: Rune = r'a'

    var f_C10_594_884011: Int8 = 1i8

    public mut prop p_85_7920: Int8 {
        get() {
            1i8
        }
        set(v) {
            0
        }
    }

    public override func merge_i5_1(input: String, data: Array<Int64>, value: String): String {
        __trace.append("[C10.merge_i5_1]")
        "hello"
    }

    public override func process_i5_2(): UInt16 {
        __trace.append("[C10.process_i5_2]")
        1u16
    }

    public override func fetch_i5_4(input: String, data: Int8): Int64 {
        __trace.append("[C10.fetch_i5_4]")
        return super.fetch_i5_4("hello", 1i8)
    }

    public override func compare_i3_2(input: String, data: Int8): Int64 {
        __trace.append("[C10.compare_i3_2]")
        1i64
    }

    public override func analyze_i3_4(input: Float32): String {
        __trace.append("[C10.analyze_i3_4]")
        return super.analyze_i3_4(114.514000f32)
    }

    public override func convert_i3_6(input: Int32): Array<Int64> {
        __trace.append("[C10.convert_i3_6]")
        Array<Int64>()
    }

    public override func buildResult_i3_8(input: Int32, data: Array<Int64>): Array<Int64> {
        __trace.append("[C10.buildResult_i3_8]")
        Array<Int64>()
    }

    public override func query_i3_10(input: Array<Int64>): Array<Int64> {
        __trace.append("[C10.query_i3_10]")
        return super.query_i3_10(Array<Int64>())
    }

    public init() {
    }
}

public class C11<T0, T1> <: O8 {
    var f_C11_595_101767: Rune = r'a'

    let f_C11_596_211830: Bool = true

    public override func execute_i3_0(input: Rune): Array<Int64> {
        __trace.append("[C11.execute_i3_0]")
        return super.execute_i3_0(r'a')
    }

    public override func compare_i3_2(input: String, data: Int8): Int64 {
        __trace.append("[C11.compare_i3_2]")
        1i64
    }

    public override func query_i3_3(): UInt16 {
        __trace.append("[C11.query_i3_3]")
        return super.query_i3_3()
    }

    public override func convert_i3_6(input: Int32): Array<Int64> {
        __trace.append("[C11.convert_i3_6]")
        Array<Int64>()
    }

    public override func buildResult_i3_8(input: Int32, data: Array<Int64>): Array<Int64> {
        __trace.append("[C11.buildResult_i3_8]")
        Array<Int64>()
    }

    public override func resolve_i3_9(input: Int8, data: UInt16): Int64 {
        __trace.append("[C11.resolve_i3_9]")
        1i64
    }

    public override func query_i3_10(input: Array<Int64>): Array<Int64> {
        __trace.append("[C11.query_i3_10]")
        Array<Int64>()
    }
}

public class C12<T0, T1> <: A2 {}

public class C13 <: O0 {
    let f_C13_597_236897: Int32 = 1i32

    let f_C13_598_25712: Int16 = 1i16

    var f_C13_599_741961: Rune = r'a'

    public prop p_86_254: Float32 {
        get() {
            114.514000f32
        }
    }

    public override func serialize_i14_0(input: Bool): Float64 {
        __trace.append("[C13.serialize_i14_0]")
        114.514000f64
    }

    public override func synthesize_i14_2(): UInt8 {
        __trace.append("[C13.synthesize_i14_2]")
        1u8
    }

    public override func calculate_i14_3(input: Unit, data: UInt64, value: Bool): Unit {
        __trace.append("[C13.calculate_i14_3]")
        return
    }

    public override func compute_i7_0(input: Int8, data: UInt8): Bool {
        __trace.append("[C13.compute_i7_0]")
        true
    }

    public override func handleEvent_i7_2(): Bool {
        __trace.append("[C13.handleEvent_i7_2]")
        return super.handleEvent_i7_2()
    }

    public override func checkState_i7_4(input: Bool, data: Int16): Float32 {
        __trace.append("[C13.checkState_i7_4]")
        return super.checkState_i7_4(true, 1i16)
    }

    public override func evaluate_i7_5(input: Int32, data: String, value: Array<Int64>): String {
        __trace.append("[C13.evaluate_i7_5]")
        return super.evaluate_i7_5(1i32, "hello", Array<Int64>())
    }

    public override func setValue_i7_7(input: Int16): Int16 {
        __trace.append("[C13.setValue_i7_7]")
        return super.setValue_i7_7(1i16)
    }

    public override func resolve_i7_8(input: UInt8): Bool {
        __trace.append("[C13.resolve_i7_8]")
        true
    }

    public override func execute_i7_9(): Bool {
        __trace.append("[C13.execute_i7_9]")
        true
    }

    public override func compute_i10_0(input: Array<Int64>, data: String, value: Float32): String {
        __trace.append("[C13.compute_i10_0]")
        "hello"
    }

    public override func compare_i1_1(input: Int16): Array<Int64> {
        __trace.append("[C13.compare_i1_1]")
        Array<Int64>()
    }
}

public class C14 <: I7<Bool> & I1<Float64> & I2<Unit, Float64> {
    let f_C14_600_96859: Rune = r'a'

    public func compute_i7_0(input: Int8, data: UInt8): Bool {
        __trace.append("[C14.compute_i7_0]")
        true
    }

    public func calculate_i7_1(input: Unit): Bool {
        __trace.append("[C14.calculate_i7_1]")
        true
    }

    public func handleEvent_i7_2(): Bool {
        __trace.append("[C14.handleEvent_i7_2]")
        true
    }

    public func process_i7_3(input: Rune, data: Bool): Bool {
        __trace.append("[C14.process_i7_3]")
        true
    }

    public override func checkState_i7_4(input: Bool, data: Int16): Float32 {
        __trace.append("[C14.checkState_i7_4]")
        114.514000f32
    }

    public func evaluate_i7_5(input: Int32, data: String, value: Array<Int64>): String {
        __trace.append("[C14.evaluate_i7_5]")
        "hello"
    }

    public func transform_i7_6(input: Array<Int64>, data: Bool): Bool {
        __trace.append("[C14.transform_i7_6]")
        true
    }

    public func setValue_i7_7(input: Int16): Int16 {
        __trace.append("[C14.setValue_i7_7]")
        1i16
    }

    public func resolve_i7_8(input: UInt8): Bool {
        __trace.append("[C14.resolve_i7_8]")
        true
    }

    public func execute_i7_9(): Bool {
        __trace.append("[C14.execute_i7_9]")
        true
    }

    public func update_i7_10(input: Bool): Bool {
        __trace.append("[C14.update_i7_10]")
        true
    }

    public func compute_i10_0(input: Array<Int64>, data: String, value: Float32): String {
        __trace.append("[C14.compute_i10_0]")
        "hello"
    }

    public func analyze_i10_1(input: Array<Int64>): Float32 {
        __trace.append("[C14.analyze_i10_1]")
        114.514000f32
    }

    public func initialize_i10_2(input: UInt32, data: Rune, value: Rune): Rune {
        __trace.append("[C14.initialize_i10_2]")
        r'a'
    }

    public func synthesize_i10_3(): Int16 {
        __trace.append("[C14.synthesize_i10_3]")
        1i16
    }

    public func setValue_i1_0(): Float64 {
        __trace.append("[C14.setValue_i1_0]")
        114.514000f64
    }

    public func compare_i1_1(input: Int16): Array<Int64> {
        __trace.append("[C14.compare_i1_1]")
        Array<Int64>()
    }

    public func buildResult_i1_3(input: Bool, data: Float64, value: Unit): UInt16 {
        __trace.append("[C14.buildResult_i1_3]")
        1u16
    }

    public func setValue_i2_1(input: Unit, data: Float64): Unit {
        __trace.append("[C14.setValue_i2_1]")
        return
    }

    public func buildResult_i2_2(input: Int32, data: UInt64, value: Int32): Float64 {
        __trace.append("[C14.buildResult_i2_2]")
        114.514000f64
    }

    public func query_i2_3(input: String): Float64 {
        __trace.append("[C14.query_i2_3]")
        114.514000f64
    }
}

public class C15<T0> <: O5 {
    var f_C15_601_108876: Rune = r'a'

    public override func compare_i5_0(input: String, data: Bool, value: String): Bool {
        __trace.append("[C15.compare_i5_0]")
        return super.compare_i5_0("hello", true, "hello")
    }

    public override func merge_i5_1(input: String, data: Array<Int64>, value: String): String {
        __trace.append("[C15.merge_i5_1]")
        "hello"
    }

    public override func process_i5_2(): UInt16 {
        __trace.append("[C15.process_i5_2]")
        return super.process_i5_2()
    }

    public override func query_i5_3(input: Unit, data: Float32): String {
        __trace.append("[C15.query_i5_3]")
        "hello"
    }

    public override func execute_i3_0(input: Rune): Array<Int64> {
        __trace.append("[C15.execute_i3_0]")
        Array<Int64>()
    }

    public override func resolve_i3_1(input: Int32, data: Array<Int64>): Int64 {
        __trace.append("[C15.resolve_i3_1]")
        1i64
    }

    public override func compare_i3_2(input: String, data: Int8): Int64 {
        __trace.append("[C15.compare_i3_2]")
        1i64
    }

    public override func analyze_i3_4(input: Float32): String {
        __trace.append("[C15.analyze_i3_4]")
        return super.analyze_i3_4(114.514000f32)
    }

    public override func calculate_i3_5(input: Rune): UInt32 {
        __trace.append("[C15.calculate_i3_5]")
        1u32
    }

    public override func query_i3_10(input: Array<Int64>): Array<Int64> {
        __trace.append("[C15.query_i3_10]")
        Array<Int64>()
    }

    public init() {
    }
}

public class C16<T0, T1> <: O4 {
    let f_C16_602_784802: Float32 = 114.514000f32

    public init() {
    }
}

public class C17 <: A0 {
    var f_C17_603_996048: Int16 = 1i16

    public init() {
    }
}

public class C18 <: O8 {
    public override func execute_i3_0(input: Rune): Array<Int64> {
        __trace.append("[C18.execute_i3_0]")
        return super.execute_i3_0(r'a')
    }

    public override func analyze_i3_4(input: Float32): String {
        __trace.append("[C18.analyze_i3_4]")
        "hello"
    }

    public override func calculate_i3_5(input: Rune): UInt32 {
        __trace.append("[C18.calculate_i3_5]")
        1u32
    }

    public override func buildResult_i3_8(input: Int32, data: Array<Int64>): Array<Int64> {
        __trace.append("[C18.buildResult_i3_8]")
        Array<Int64>()
    }

    public override func query_i3_10(input: Array<Int64>): Array<Int64> {
        __trace.append("[C18.query_i3_10]")
        return super.query_i3_10(Array<Int64>())
    }

    public static func create_C18(): C18 {
        __trace.append("[C18.create_C18]")
        C18()
    }
}

public class C19 <: I11<Rune, UInt64> {
    var f_C19_604_690722: Int16 = 1i16

    var f_C19_605_742578: Rune = r'a'

    public func merge_i11_0(): UInt8 {
        __trace.append("[C19.merge_i11_0]")
        1u8
    }

    public func execute_i11_2(input: Int32, data: Float32): Rune {
        __trace.append("[C19.execute_i11_2]")
        r'a'
    }

    public override func initialize_i11_4(input: UInt64, data: UInt64): Int16 {
        __trace.append("[C19.initialize_i11_4]")
        1i16
    }

    public func convert_i11_5(input: Int32, data: Int32): Rune {
        __trace.append("[C19.convert_i11_5]")
        r'a'
    }

    public init() {
    }
}

public class C20<T0> <: O6 {
    public override func serialize_i14_0(input: Bool): Float64 {
        __trace.append("[C20.serialize_i14_0]")
        114.514000f64
    }

    public override func compute_i7_0(input: Int8, data: UInt8): Bool {
        __trace.append("[C20.compute_i7_0]")
        true
    }

    public override func calculate_i7_1(input: Unit): Bool {
        __trace.append("[C20.calculate_i7_1]")
        true
    }

    public override func checkState_i7_4(input: Bool, data: Int16): Float32 {
        __trace.append("[C20.checkState_i7_4]")
        114.514000f32
    }

    public override func update_i7_10(input: Bool): Bool {
        __trace.append("[C20.update_i7_10]")
        return super.update_i7_10(true)
    }

    public override func analyze_i10_1(input: Array<Int64>): Float32 {
        __trace.append("[C20.analyze_i10_1]")
        114.514000f32
    }

    public override func initialize_i10_2(input: UInt32, data: Rune, value: Rune): Rune {
        __trace.append("[C20.initialize_i10_2]")
        r'a'
    }

    public override func synthesize_i10_3(): Int16 {
        __trace.append("[C20.synthesize_i10_3]")
        1i16
    }

    public override func setValue_i1_0(): Float64 {
        __trace.append("[C20.setValue_i1_0]")
        return super.setValue_i1_0()
    }

    public override func compare_i1_1(input: Int16): Array<Int64> {
        __trace.append("[C20.compare_i1_1]")
        return super.compare_i1_1(1i16)
    }

    public init() {
    }
}

public class C21<T0> <: O4 {
    public init() {
    }
}

public class C22 <: O0 {
    public override func serialize_i14_0(input: Bool): Float64 {
        __trace.append("[C22.serialize_i14_0]")
        return super.serialize_i14_0(true)
    }

    public override func synthesize_i14_2(): UInt8 {
        __trace.append("[C22.synthesize_i14_2]")
        return super.synthesize_i14_2()
    }

    public override func calculate_i7_1(input: Unit): Bool {
        __trace.append("[C22.calculate_i7_1]")
        true
    }

    public override func handleEvent_i7_2(): Bool {
        __trace.append("[C22.handleEvent_i7_2]")
        true
    }

    public override func process_i7_3(input: Rune, data: Bool): Bool {
        __trace.append("[C22.process_i7_3]")
        return super.process_i7_3(r'a', true)
    }

    public override func checkState_i7_4(input: Bool, data: Int16): Float32 {
        __trace.append("[C22.checkState_i7_4]")
        114.514000f32
    }

    public override func transform_i7_6(input: Array<Int64>, data: Bool): Bool {
        __trace.append("[C22.transform_i7_6]")
        true
    }

    public override func setValue_i7_7(input: Int16): Int16 {
        __trace.append("[C22.setValue_i7_7]")
        1i16
    }

    public override func resolve_i7_8(input: UInt8): Bool {
        __trace.append("[C22.resolve_i7_8]")
        true
    }

    public override func execute_i7_9(): Bool {
        __trace.append("[C22.execute_i7_9]")
        true
    }

    public override func update_i7_10(input: Bool): Bool {
        __trace.append("[C22.update_i7_10]")
        true
    }

    public override func compute_i10_0(input: Array<Int64>, data: String, value: Float32): String {
        __trace.append("[C22.compute_i10_0]")
        "hello"
    }

    public override func analyze_i10_1(input: Array<Int64>): Float32 {
        __trace.append("[C22.analyze_i10_1]")
        114.514000f32
    }

    public override func initialize_i10_2(input: UInt32, data: Rune, value: Rune): Rune {
        __trace.append("[C22.initialize_i10_2]")
        r'a'
    }

    public override func compare_i1_1(input: Int16): Array<Int64> {
        __trace.append("[C22.compare_i1_1]")
        return super.compare_i1_1(1i16)
    }

    public static func create_C22(): C22 {
        __trace.append("[C22.create_C22]")
        C22()
    }
}

public enum E0 {
    | A(String)
}

public enum E1 {
    | A
}

public enum E2 {
    | A(UInt16, UInt64)
}

public enum E3 {
    | A(UInt8)
    | B
}

public enum E4 {
    | A(String, Rune)
}

public enum E5 {
    | A(Float32)
    | B
    | C

    public func describe(self: Bool): UInt64 {
        __trace.append("[E5.describe]")
        1u64
    }
}

public struct S0 {
    var f_606_897345: UInt16 = 1u16

    var f_607_52024: Rune = r'a'
}

public struct S1 {
    var f_608_174255: Rune = r'a'

    var f_609_835406: UInt32 = 1u32
}

public struct S2 {
    var f_610_749190: Int64 = 1i64

    var f_611_180817: Int16 = 1i16
}

public struct S3 {
    var f_612_281363: Int8 = 1i8

    var f_613_519267: Float64 = 114.514000f64
}

public class BBB {
    public func goo(): Int64 {
        __trace.append("[BBB.goo]")
        1i64
    }
}

extend C8 <: I13<UInt16, UInt32> {
    public func buildResult_i13_1(input: Bool, data: UInt64, value: Array<Int64>): UInt64 {
        __trace.append("[extend_C8_I13.buildResult_i13_1]")
        1u64
    }
    public func evaluate_i13_2(): UInt16 {
        __trace.append("[extend_C8_I13.evaluate_i13_2]")
        1u16
    }
    public func resolve_i13_3(): UInt16 {
        __trace.append("[extend_C8_I13.resolve_i13_3]")
        1u16
    }
    public func synthesize_i13_6(): UInt16 {
        __trace.append("[extend_C8_I13.synthesize_i13_6]")
        1u16
    }
    public func resolve_i13_7(): String {
        __trace.append("[extend_C8_I13.resolve_i13_7]")
        "hello"
    }
    public func compute_i13_8(input: UInt32, data: Int8): UInt8 {
        __trace.append("[extend_C8_I13.compute_i13_8]")
        1u8
    }
    public func finalize_i13_9(input: UInt16): UInt32 {
        __trace.append("[extend_C8_I13.finalize_i13_9]")
        1u32
    }
}

extend O8 <: I1<Float64> {
    public func setValue_i1_0(): Float64 {
        __trace.append("[extend_O8_I1.setValue_i1_0]")
        114.514000f64
    }
    public func compare_i1_1(input: Int16): Array<Int64> {
        __trace.append("[extend_O8_I1.compare_i1_1]")
        Array<Int64>()
    }
    public func buildResult_i1_3(input: Bool, data: Float64, value: Unit): UInt16 {
        __trace.append("[extend_O8_I1.buildResult_i1_3]")
        1u16
    }
}

func call_0<T0>(a: T0): Unit where T0 <: I7<Bool> & I14<Int64, Unit> {
    a.compute_i7_0(1i8, 1u8)
    a.calculate_i7_1(())
    a.handleEvent_i7_2()
    a.evaluate_i7_5(1i32, "hello", Array<Int64>())
    a.setValue_i7_7(1i16)
    a.resolve_i7_8(1u8)
    a.execute_i7_9()
    a.update_i7_10(true)
}

func call_1<T0>(a: T0): Unit where T0 <: I6<Unit> & I10<Rune, String> {
    a.update_i6_0()
    a.getValue_i6_2(r'a')
    a.getValue_i6_4()
}

func call_2<T0>(a: T0): Unit where T0 <: I5<String> {
    a.process_i5_2()
    a.query_i5_3((), 114.514000f32)
}

func call_3<T0>(a: T0): Unit where T0 <: I3<Array<Int64>> {
    a.execute_i3_0(r'a')
    a.compare_i3_2("hello", 1i8)
    a.query_i3_3()
    a.analyze_i3_4(114.514000f32)
    a.calculate_i3_5(r'a')
    a.convert_i3_6(1i32)
    a.resolve_i3_9(1i8, 1u16)
}

func call_4<T0>(a: T0): Unit where T0 <: I12<UInt16> & I6<Unit> {
    a.query_i12_1()
    a.buildResult_i12_4()
    a.synthesize_i12_8()
    a.convert_i12_9(true, Array<Int64>(), 1i32)
}

func call_5<T0>(a: T0): Unit where T0 <: I3<Array<Int64>> {
    a.execute_i3_0(r'a')
    a.compare_i3_2("hello", 1i8)
    a.query_i3_3()
    a.analyze_i3_4(114.514000f32)
    a.calculate_i3_5(r'a')
    a.convert_i3_6(1i32)
    a.resolve_i3_9(1i8, 1u16)
}

func call_6<T0>(a: T0): Unit where T0 <: I1<Float64> {
    a.setValue_i1_0()
    a.compare_i1_1(1i16)
}

func call_7<T0>(a: T0): Unit where T0 <: I2<Unit, Float64> & I7<Bool> {
    a.buildResult_i2_2(1i32, 1u64, 1i32)
    a.query_i2_3("hello")
}

public func tf_oracle_main(): Unit {
    let obj0: O0 = O0()
    obj0.serialize_i14_0(true)
    obj0.synthesize_i14_2()
    obj0.calculate_i14_3((), 1u64, true)
    obj0.compute_i7_0(1i8, 1u8)
    obj0.calculate_i7_1(())
    obj0.handleEvent_i7_2()
    obj0.process_i7_3(r'a', true)
    obj0.checkState_i7_4(true, 1i16)
    obj0.evaluate_i7_5(1i32, "hello", Array<Int64>())
    obj0.transform_i7_6(Array<Int64>(), true)
    obj0.setValue_i7_7(1i16)
    obj0.resolve_i7_8(1u8)
    obj0.execute_i7_9()
    obj0.update_i7_10(true)
    obj0.compute_i10_0(Array<Int64>(), "hello", 114.514000f32)
    obj0.analyze_i10_1(Array<Int64>())
    obj0.initialize_i10_2(1u32, r'a', r'a')
    obj0.synthesize_i10_3()
    obj0.setValue_i1_0()
    obj0.compare_i1_1(1i16)
    obj0.buildResult_i1_3(true, 114.514000f64, ())
    O0.create_O0()
    let iface1: I14<Int64, Unit> = O0()
    iface1.serialize_i14_0(true)
    iface1.synthesize_i14_2()
    iface1.calculate_i14_3((), 1u64, true)
    let iface2: I7<Bool> = O0()
    iface2.compute_i7_0(1i8, 1u8)
    iface2.calculate_i7_1(())
    iface2.handleEvent_i7_2()
    iface2.process_i7_3(r'a', true)
    iface2.checkState_i7_4(true, 1i16)
    iface2.evaluate_i7_5(1i32, "hello", Array<Int64>())
    iface2.transform_i7_6(Array<Int64>(), true)
    iface2.setValue_i7_7(1i16)
    iface2.resolve_i7_8(1u8)
    iface2.execute_i7_9()
    iface2.update_i7_10(true)
    let iface3: I1<Float64> = O0()
    iface3.setValue_i1_0()
    iface3.compare_i1_1(1i16)
    iface3.buildResult_i1_3(true, 114.514000f64, ())
    let obj4: O1 = O1()
    let poly5: O7 = O1()
    poly5.initialize_i10_2(1u32, r'a', r'a')
    poly5.getValue_i6_4()
    poly5.serialize_i6_6((), ())
    let obj6: O2 = O2()
    obj6.initialize_i10_2(1u32, r'a', r'a')
    obj6.getValue_i6_2(r'a')
    obj6.analyze_i6_3((), ())
    obj6.getValue_i6_4()
    obj6.serialize_i6_6((), ())
    let obj7: O3 = O3()
    obj7.compute_i10_0(Array<Int64>(), "hello", 114.514000f32)
    obj7.analyze_i10_1(Array<Int64>())
    obj7.initialize_i10_2(1u32, r'a', r'a')
    obj7.synthesize_i10_3()
    obj7.update_i6_0()
    obj7.getValue_i6_2(r'a')
    obj7.analyze_i6_3((), ())
    obj7.getValue_i6_4()
    obj7.serialize_i6_6((), ())
    O3.create_O3()
    let obj8: O4 = O4()
    let poly9: O7 = O4()
    poly9.initialize_i10_2(1u32, r'a', r'a')
    poly9.getValue_i6_4()
    poly9.serialize_i6_6((), ())
    let obj10: O5 = O5()
    obj10.compare_i5_0("hello", true, "hello")
    obj10.merge_i5_1("hello", Array<Int64>(), "hello")
    obj10.process_i5_2()
    obj10.query_i5_3((), 114.514000f32)
    obj10.fetch_i5_4("hello", 1i8)
    obj10.execute_i3_0(r'a')
    obj10.resolve_i3_1(1i32, Array<Int64>())
    obj10.compare_i3_2("hello", 1i8)
    obj10.query_i3_3()
    obj10.analyze_i3_4(114.514000f32)
    obj10.calculate_i3_5(r'a')
    obj10.convert_i3_6(1i32)
    obj10.buildResult_i3_8(1i32, Array<Int64>())
    obj10.resolve_i3_9(1i8, 1u16)
    obj10.query_i3_10(Array<Int64>())
    let iface11: I5<String> = O5()
    iface11.compare_i5_0("hello", true, "hello")
    iface11.merge_i5_1("hello", Array<Int64>(), "hello")
    iface11.process_i5_2()
    iface11.query_i5_3((), 114.514000f32)
    iface11.fetch_i5_4("hello", 1i8)
    let iface12: I3<Array<Int64>> = O5()
    iface12.execute_i3_0(r'a')
    iface12.resolve_i3_1(1i32, Array<Int64>())
    iface12.compare_i3_2("hello", 1i8)
    iface12.query_i3_3()
    iface12.analyze_i3_4(114.514000f32)
    iface12.calculate_i3_5(r'a')
    iface12.convert_i3_6(1i32)
    iface12.buildResult_i3_8(1i32, Array<Int64>())
    iface12.resolve_i3_9(1i8, 1u16)
    iface12.query_i3_10(Array<Int64>())
    let obj13: O6 = O6()
    obj13.serialize_i14_0(true)
    obj13.calculate_i14_3((), 1u64, true)
    obj13.compute_i7_0(1i8, 1u8)
    obj13.calculate_i7_1(())
    obj13.handleEvent_i7_2()
    obj13.process_i7_3(r'a', true)
    obj13.checkState_i7_4(true, 1i16)
    obj13.evaluate_i7_5(1i32, "hello", Array<Int64>())
    obj13.resolve_i7_8(1u8)
    obj13.execute_i7_9()
    obj13.update_i7_10(true)
    obj13.compute_i10_0(Array<Int64>(), "hello", 114.514000f32)
    obj13.analyze_i10_1(Array<Int64>())
    obj13.initialize_i10_2(1u32, r'a', r'a')
    obj13.synthesize_i10_3()
    obj13.setValue_i1_0()
    obj13.compare_i1_1(1i16)
    O6.create_O6()
    let poly14: O0 = O6()
    poly14.serialize_i14_0(true)
    poly14.synthesize_i14_2()
    poly14.calculate_i14_3((), 1u64, true)
    poly14.compute_i7_0(1i8, 1u8)
    poly14.calculate_i7_1(())
    poly14.handleEvent_i7_2()
    poly14.process_i7_3(r'a', true)
    poly14.checkState_i7_4(true, 1i16)
    poly14.evaluate_i7_5(1i32, "hello", Array<Int64>())
    poly14.transform_i7_6(Array<Int64>(), true)
    poly14.setValue_i7_7(1i16)
    poly14.resolve_i7_8(1u8)
    poly14.execute_i7_9()
    poly14.update_i7_10(true)
    poly14.compute_i10_0(Array<Int64>(), "hello", 114.514000f32)
    poly14.analyze_i10_1(Array<Int64>())
    poly14.initialize_i10_2(1u32, r'a', r'a')
    poly14.synthesize_i10_3()
    poly14.setValue_i1_0()
    poly14.compare_i1_1(1i16)
    poly14.buildResult_i1_3(true, 114.514000f64, ())
    let obj15: O7 = O7()
    obj15.initialize_i10_2(1u32, r'a', r'a')
    obj15.getValue_i6_4()
    obj15.serialize_i6_6((), ())
    let poly16: O2 = O7()
    poly16.initialize_i10_2(1u32, r'a', r'a')
    poly16.getValue_i6_2(r'a')
    poly16.analyze_i6_3((), ())
    poly16.getValue_i6_4()
    poly16.serialize_i6_6((), ())
    let obj17: O8 = O8()
    obj17.execute_i3_0(r'a')
    obj17.resolve_i3_1(1i32, Array<Int64>())
    obj17.compare_i3_2("hello", 1i8)
    obj17.query_i3_3()
    obj17.analyze_i3_4(114.514000f32)
    obj17.calculate_i3_5(r'a')
    obj17.convert_i3_6(1i32)
    obj17.buildResult_i3_8(1i32, Array<Int64>())
    obj17.resolve_i3_9(1i8, 1u16)
    obj17.query_i3_10(Array<Int64>())
    let obj18: O9 = O9()
    obj18.handleEvent_i12_0(true, r'a', 1u16)
    obj18.query_i12_1()
    obj18.serialize_i12_2("hello", 1u16, 1u64)
    obj18.convert_i12_3(1u16, 1u8, 1i64)
    obj18.buildResult_i12_4()
    obj18.getValue_i12_6(1i16, 1u16, 1u16)
    obj18.synthesize_i12_8()
    obj18.convert_i12_9(true, Array<Int64>(), 1i32)
    obj18.serialize_i12_10(1u16, "hello")
    obj18.compute_i7_0(1i8, 1u8)
    obj18.calculate_i7_1(())
    obj18.handleEvent_i7_2()
    obj18.process_i7_3(r'a', true)
    obj18.checkState_i7_4(true, 1i16)
    obj18.evaluate_i7_5(1i32, "hello", Array<Int64>())
    obj18.transform_i7_6(Array<Int64>(), true)
    obj18.setValue_i7_7(1i16)
    obj18.resolve_i7_8(1u8)
    obj18.execute_i7_9()
    obj18.update_i7_10(true)
    obj18.compute_i10_0(Array<Int64>(), "hello", 114.514000f32)
    obj18.analyze_i10_1(Array<Int64>())
    obj18.initialize_i10_2(1u32, r'a', r'a')
    obj18.synthesize_i10_3()
    obj18.update_i6_0()
    obj18.getValue_i6_2(r'a')
    obj18.analyze_i6_3((), ())
    obj18.getValue_i6_4()
    obj18.serialize_i6_6((), ())
    let obj19: C0 = C0()
    obj19.execute_i3_0(r'a')
    obj19.resolve_i3_1(1i32, Array<Int64>())
    obj19.compare_i3_2("hello", 1i8)
    obj19.query_i3_3()
    obj19.analyze_i3_4(114.514000f32)
    obj19.calculate_i3_5(r'a')
    obj19.convert_i3_6(1i32)
    obj19.buildResult_i3_8(1i32, Array<Int64>())
    obj19.resolve_i3_9(1i8, 1u16)
    obj19.query_i3_10(Array<Int64>())
    obj19.update_i6_0()
    obj19.getValue_i6_2(r'a')
    obj19.analyze_i6_3((), ())
    obj19.getValue_i6_4()
    obj19.serialize_i6_6((), ())
    let obj20: C2 = C2()
    C2.create_C2()
    let obj21: C3 = C3()
    C3.create_C3()
    let poly22: A0 = C3()
    let obj23: C4 = C4()
    obj23.compare_i3_2("hello", 1i8)
    obj23.query_i3_3()
    obj23.analyze_i3_4(114.514000f32)
    obj23.convert_i3_6(1i32)
    obj23.resolve_i3_9(1i8, 1u16)
    let obj24: C8 = C8()
    let obj25: C13 = C13()
    obj25.serialize_i14_0(true)
    obj25.synthesize_i14_2()
    obj25.calculate_i14_3((), 1u64, true)
    obj25.compute_i7_0(1i8, 1u8)
    obj25.handleEvent_i7_2()
    obj25.checkState_i7_4(true, 1i16)
    obj25.evaluate_i7_5(1i32, "hello", Array<Int64>())
    obj25.setValue_i7_7(1i16)
    obj25.resolve_i7_8(1u8)
    obj25.execute_i7_9()
    obj25.compute_i10_0(Array<Int64>(), "hello", 114.514000f32)
    obj25.compare_i1_1(1i16)
    let obj26: C14 = C14()
    obj26.compute_i7_0(1i8, 1u8)
    obj26.calculate_i7_1(())
    obj26.handleEvent_i7_2()
    obj26.process_i7_3(r'a', true)
    obj26.checkState_i7_4(true, 1i16)
    obj26.evaluate_i7_5(1i32, "hello", Array<Int64>())
    obj26.transform_i7_6(Array<Int64>(), true)
    obj26.setValue_i7_7(1i16)
    obj26.resolve_i7_8(1u8)
    obj26.execute_i7_9()
    obj26.update_i7_10(true)
    obj26.compute_i10_0(Array<Int64>(), "hello", 114.514000f32)
    obj26.analyze_i10_1(Array<Int64>())
    obj26.initialize_i10_2(1u32, r'a', r'a')
    obj26.synthesize_i10_3()
    obj26.setValue_i1_0()
    obj26.compare_i1_1(1i16)
    obj26.buildResult_i1_3(true, 114.514000f64, ())
    obj26.setValue_i2_1((), 114.514000f64)
    obj26.buildResult_i2_2(1i32, 1u64, 1i32)
    obj26.query_i2_3("hello")
    let obj27: C17 = C17()
    let poly28: A0 = C17()
    let obj29: C18 = C18()
    obj29.execute_i3_0(r'a')
    obj29.analyze_i3_4(114.514000f32)
    obj29.calculate_i3_5(r'a')
    obj29.buildResult_i3_8(1i32, Array<Int64>())
    obj29.query_i3_10(Array<Int64>())
    C18.create_C18()
    let poly30: O8 = C18()
    poly30.execute_i3_0(r'a')
    poly30.resolve_i3_1(1i32, Array<Int64>())
    poly30.compare_i3_2("hello", 1i8)
    poly30.query_i3_3()
    poly30.analyze_i3_4(114.514000f32)
    poly30.calculate_i3_5(r'a')
    poly30.convert_i3_6(1i32)
    poly30.buildResult_i3_8(1i32, Array<Int64>())
    poly30.resolve_i3_9(1i8, 1u16)
    poly30.query_i3_10(Array<Int64>())
    let obj31: C19 = C19()
    obj31.merge_i11_0()
    obj31.execute_i11_2(1i32, 114.514000f32)
    obj31.initialize_i11_4(1u64, 1u64)
    obj31.convert_i11_5(1i32, 1i32)
    let obj32: C22 = C22()
    obj32.serialize_i14_0(true)
    obj32.synthesize_i14_2()
    obj32.calculate_i7_1(())
    obj32.handleEvent_i7_2()
    obj32.process_i7_3(r'a', true)
    obj32.checkState_i7_4(true, 1i16)
    obj32.transform_i7_6(Array<Int64>(), true)
    obj32.setValue_i7_7(1i16)
    obj32.resolve_i7_8(1u8)
    obj32.execute_i7_9()
    obj32.update_i7_10(true)
    obj32.compute_i10_0(Array<Int64>(), "hello", 114.514000f32)
    obj32.analyze_i10_1(Array<Int64>())
    obj32.initialize_i10_2(1u32, r'a', r'a')
    obj32.compare_i1_1(1i16)
    C22.create_C22()
    let poly33: O0 = C22()
    poly33.serialize_i14_0(true)
    poly33.synthesize_i14_2()
    poly33.calculate_i14_3((), 1u64, true)
    poly33.compute_i7_0(1i8, 1u8)
    poly33.calculate_i7_1(())
    poly33.handleEvent_i7_2()
    poly33.process_i7_3(r'a', true)
    poly33.checkState_i7_4(true, 1i16)
    poly33.evaluate_i7_5(1i32, "hello", Array<Int64>())
    poly33.transform_i7_6(Array<Int64>(), true)
    poly33.setValue_i7_7(1i16)
    poly33.resolve_i7_8(1u8)
    poly33.execute_i7_9()
    poly33.update_i7_10(true)
    poly33.compute_i10_0(Array<Int64>(), "hello", 114.514000f32)
    poly33.analyze_i10_1(Array<Int64>())
    poly33.initialize_i10_2(1u32, r'a', r'a')
    poly33.synthesize_i10_3()
    poly33.setValue_i1_0()
    poly33.compare_i1_1(1i16)
    poly33.buildResult_i1_3(true, 114.514000f64, ())
    let obj34: E0 = E0.A("hello")
    let obj35: E1 = E1.A
    let obj36: E2 = E2.A(1u16, 1u64)
    let obj37: E3 = E3.A(1u8)
    let obj38: E4 = E4.A("hello", r'a')
    let obj39: E5 = E5.A(114.514000f32)
    let obj40: S0 = S0()
    let obj41: S1 = S1()
    let obj42: S2 = S2()
    let obj43: S3 = S3()
    call_0<O0>(O0())
    call_1<O3>(O3())
    call_2<O5>(O5())
    call_3<O8>(O8())
    call_4<O9>(O9())
    call_5<C0>(C0())
    call_6<C14>(C14())
    call_7<C14>(C14())
    let ext0: I13<UInt16, UInt32> = C8()
    ext0.buildResult_i13_1(true, 1u64, Array<Int64>())
    ext0.evaluate_i13_2()
    ext0.resolve_i13_3()
    ext0.synthesize_i13_6()
    ext0.resolve_i13_7()
    ext0.compute_i13_8(1u32, 1i8)
    ext0.finalize_i13_9(1u16)
    let ext1: I1<Float64> = O8()
    ext1.setValue_i1_0()
    ext1.compare_i1_1(1i16)
    ext1.buildResult_i1_3(true, 114.514000f64, ())
    if (__trace.toString() ==
        "[O0.serialize_i14_0][O0.synthesize_i14_2][O0.calculate_i14_3][O0.compute_i7_0][O0.calculate_i7_1][O0.handleEvent_i7_2][O0.process_i7_3][O0.checkState_i7_4][O0.evaluate_i7_5][O0.transform_i7_6][O0.setValue_i7_7][O0.resolve_i7_8][O0.execute_i7_9][O0.update_i7_10][O0.compute_i10_0][O0.analyze_i10_1][O0.initialize_i10_2][O0.synthesize_i10_3][O0.setValue_i1_0][O0.compare_i1_1][O0.buildResult_i1_3][O0.create_O0][O0.serialize_i14_0][O0.synthesize_i14_2][O0.calculate_i14_3][O0.compute_i7_0][O0.calculate_i7_1][O0.handleEvent_i7_2][O0.process_i7_3][O0.checkState_i7_4][O0.evaluate_i7_5][O0.transform_i7_6][O0.setValue_i7_7][O0.resolve_i7_8][O0.execute_i7_9][O0.update_i7_10][O0.setValue_i1_0][O0.compare_i1_1][O0.buildResult_i1_3][O7.initialize_i10_2][O7.getValue_i6_4][O7.serialize_i6_6][O2.initialize_i10_2][O2.getValue_i6_2][O3.getValue_i6_2][O2.analyze_i6_3][O3.analyze_i6_3][O2.getValue_i6_4][O2.serialize_i6_6][O3.compute_i10_0][O3.analyze_i10_1][O3.initialize_i10_2][O3.synthesize_i10_3][O3.update_i6_0][O3.getValue_i6_2][O3.analyze_i6_3][O3.getValue_i6_4][O3.serialize_i6_6][O3.create_O3][O7.initialize_i10_2][O7.getValue_i6_4][O7.serialize_i6_6][O5.compare_i5_0][O5.merge_i5_1][O5.process_i5_2][O5.query_i5_3][O5.fetch_i5_4][O5.execute_i3_0][O5.resolve_i3_1][O5.compare_i3_2][O5.query_i3_3][O5.analyze_i3_4][O5.calculate_i3_5][O5.convert_i3_6][O5.buildResult_i3_8][O5.resolve_i3_9][O5.query_i3_10][O5.compare_i5_0][O5.merge_i5_1][O5.process_i5_2][O5.query_i5_3][O5.fetch_i5_4][O5.execute_i3_0][O5.resolve_i3_1][O5.compare_i3_2][O5.query_i3_3][O5.analyze_i3_4][O5.calculate_i3_5][O5.convert_i3_6][O5.buildResult_i3_8][O5.resolve_i3_9][O5.query_i3_10][O6.serialize_i14_0][O0.serialize_i14_0][O6.calculate_i14_3][O0.calculate_i14_3][O6.compute_i7_0][O6.calculate_i7_1][O0.calculate_i7_1][O6.handleEvent_i7_2][O6.process_i7_3][O6.checkState_i7_4][O6.evaluate_i7_5][O6.resolve_i7_8][O0.resolve_i7_8][O6.execute_i7_9][O6.update_i7_10][O6.compute_i10_0][O0.compute_i10_0][O6.analyze_i10_1][O6.initialize_i10_2][O0.initialize_i10_2][O6.synthesize_i10_3][O0.synthesize_i10_3][O6.setValue_i1_0][O6.compare_i1_1][O0.compare_i1_1][O6.create_O6][O6.serialize_i14_0][O0.serialize_i14_0][O0.synthesize_i14_2][O6.calculate_i14_3][O0.calculate_i14_3][O6.compute_i7_0][O6.calculate_i7_1][O0.calculate_i7_1][O6.handleEvent_i7_2][O6.process_i7_3][O6.checkState_i7_4][O6.evaluate_i7_5][O0.transform_i7_6][O0.setValue_i7_7][O6.resolve_i7_8][O0.resolve_i7_8][O6.execute_i7_9][O6.update_i7_10][O6.compute_i10_0][O0.compute_i10_0][O6.analyze_i10_1][O6.initialize_i10_2][O0.initialize_i10_2][O6.synthesize_i10_3][O0.synthesize_i10_3][O6.setValue_i1_0][O6.compare_i1_1][O0.compare_i1_1][O0.buildResult_i1_3][O7.initialize_i10_2][O7.getValue_i6_4][O7.serialize_i6_6][O7.initialize_i10_2][O2.getValue_i6_2][O3.getValue_i6_2][O2.analyze_i6_3][O3.analyze_i6_3][O7.getValue_i6_4][O7.serialize_i6_6][O8.execute_i3_0][O8.resolve_i3_1][O8.compare_i3_2][O8.query_i3_3][O8.analyze_i3_4][O8.calculate_i3_5][O8.convert_i3_6][O8.buildResult_i3_8][O8.resolve_i3_9][O8.query_i3_10][O9.handleEvent_i12_0][O9.query_i12_1][O9.serialize_i12_2][O9.convert_i12_3][O9.buildResult_i12_4][O9.getValue_i12_6][O9.synthesize_i12_8][O9.convert_i12_9][O9.serialize_i12_10][O9.compute_i7_0][O9.calculate_i7_1][O9.handleEvent_i7_2][O9.process_i7_3][O9.checkState_i7_4][O9.evaluate_i7_5][O9.transform_i7_6][O9.setValue_i7_7][O9.resolve_i7_8][O9.execute_i7_9][O9.update_i7_10][O9.compute_i10_0][O9.analyze_i10_1][O9.initialize_i10_2][O9.synthesize_i10_3][O9.update_i6_0][O9.getValue_i6_2][O9.analyze_i6_3][O9.getValue_i6_4][O9.serialize_i6_6][C0.execute_i3_0][C0.resolve_i3_1][C0.compare_i3_2][C0.query_i3_3][C0.analyze_i3_4][C0.calculate_i3_5][C0.convert_i3_6][C0.buildResult_i3_8][C0.resolve_i3_9][C0.query_i3_10][C0.update_i6_0][C0.getValue_i6_2][C0.analyze_i6_3][C0.getValue_i6_4][C0.serialize_i6_6][C2.create_C2][C3.create_C3][C4.compare_i3_2][C4.query_i3_3][O8.query_i3_3][C4.analyze_i3_4][C4.convert_i3_6][O8.convert_i3_6][C4.resolve_i3_9][C13.serialize_i14_0][C13.synthesize_i14_2][C13.calculate_i14_3][C13.compute_i7_0][C13.handleEvent_i7_2][O0.handleEvent_i7_2][C13.checkState_i7_4][O0.checkState_i7_4][C13.evaluate_i7_5][O0.evaluate_i7_5][C13.setValue_i7_7][O0.setValue_i7_7][C13.resolve_i7_8][C13.execute_i7_9][C13.compute_i10_0][C13.compare_i1_1][C14.compute_i7_0][C14.calculate_i7_1][C14.handleEvent_i7_2][C14.process_i7_3][C14.checkState_i7_4][C14.evaluate_i7_5][C14.transform_i7_6][C14.setValue_i7_7][C14.resolve_i7_8][C14.execute_i7_9][C14.update_i7_10][C14.compute_i10_0][C14.analyze_i10_1][C14.initialize_i10_2][C14.synthesize_i10_3][C14.setValue_i1_0][C14.compare_i1_1][C14.buildResult_i1_3][C14.setValue_i2_1][C14.buildResult_i2_2][C14.query_i2_3][C18.execute_i3_0][O8.execute_i3_0][C18.analyze_i3_4][C18.calculate_i3_5][C18.buildResult_i3_8][C18.query_i3_10][O8.query_i3_10][C18.create_C18][C18.execute_i3_0][O8.execute_i3_0][O8.resolve_i3_1][O8.compare_i3_2][O8.query_i3_3][C18.analyze_i3_4][C18.calculate_i3_5][O8.convert_i3_6][C18.buildResult_i3_8][O8.resolve_i3_9][C18.query_i3_10][O8.query_i3_10][C19.merge_i11_0][C19.execute_i11_2][C19.initialize_i11_4][C19.convert_i11_5][C22.serialize_i14_0][O0.serialize_i14_0][C22.synthesize_i14_2][O0.synthesize_i14_2][C22.calculate_i7_1][C22.handleEvent_i7_2][C22.process_i7_3][O0.process_i7_3][C22.checkState_i7_4][C22.transform_i7_6][C22.setValue_i7_7][C22.resolve_i7_8][C22.execute_i7_9][C22.update_i7_10][C22.compute_i10_0][C22.analyze_i10_1][C22.initialize_i10_2][C22.compare_i1_1][O0.compare_i1_1][C22.create_C22][C22.serialize_i14_0][O0.serialize_i14_0][C22.synthesize_i14_2][O0.synthesize_i14_2][O0.calculate_i14_3][O0.compute_i7_0][C22.calculate_i7_1][C22.handleEvent_i7_2][C22.process_i7_3][O0.process_i7_3][C22.checkState_i7_4][O0.evaluate_i7_5][C22.transform_i7_6][C22.setValue_i7_7][C22.resolve_i7_8][C22.execute_i7_9][C22.update_i7_10][C22.compute_i10_0][C22.analyze_i10_1][C22.initialize_i10_2][O0.synthesize_i10_3][O0.setValue_i1_0][C22.compare_i1_1][O0.compare_i1_1][O0.buildResult_i1_3][O0.compute_i7_0][O0.calculate_i7_1][O0.handleEvent_i7_2][O0.evaluate_i7_5][O0.setValue_i7_7][O0.resolve_i7_8][O0.execute_i7_9][O0.update_i7_10][O3.update_i6_0][O3.getValue_i6_2][O3.getValue_i6_4][O5.process_i5_2][O5.query_i5_3][O8.execute_i3_0][O8.compare_i3_2][O8.query_i3_3][O8.analyze_i3_4][O8.calculate_i3_5][O8.convert_i3_6][O8.resolve_i3_9][O9.query_i12_1][O9.buildResult_i12_4][O9.synthesize_i12_8][O9.convert_i12_9][C0.execute_i3_0][C0.compare_i3_2][C0.query_i3_3][C0.analyze_i3_4][C0.calculate_i3_5][C0.convert_i3_6][C0.resolve_i3_9][C14.setValue_i1_0][C14.compare_i1_1][C14.buildResult_i2_2][C14.query_i2_3][extend_C8_I13.buildResult_i13_1][extend_C8_I13.evaluate_i13_2][extend_C8_I13.resolve_i13_3][extend_C8_I13.synthesize_i13_6][extend_C8_I13.resolve_i13_7][extend_C8_I13.compute_i13_8][extend_C8_I13.finalize_i13_9][extend_O8_I1.setValue_i1_0][extend_O8_I1.compare_i1_1][extend_O8_I1.buildResult_i1_3]") {
        println("TF_ORACLE_OK")
    } else {
        println("MISMATCH " + __trace.toString())
    }
}

protected func gfunc_818511(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v11057121: String = "hello world"
    let v1115080: Float64 = 114.514000f64
    gfunc_818476(depth - 1i64)
    gfunc_818412(depth - 1i64)
    gfunc_818476(depth - 1i64)
    gfunc_818488(depth - 1i64)
    gfunc_818435(depth - 1i64)
    gfunc_818435(depth - 1i64)
    gfunc_818476(depth - 1i64)
    gfunc_818418(depth - 1i64)
    gfunc_818418(depth - 1i64)
    gfunc_818476(depth - 1i64)
}
