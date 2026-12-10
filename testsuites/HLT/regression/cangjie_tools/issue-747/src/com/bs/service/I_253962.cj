/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

internal package corp::package_fuzz.com.bs.service

import corp::pkg_macro_1.mfunc_868621
import corp::package_fuzz.com.bs.service.util.Clazz_345430
import corp::pkg_lib_3.com.bs.domain.Clazz_345441

public interface I_253962 {
    func merge_i11_0(depth: Int64): UInt8

    public static func analyze_i11_1(depth: Int64): Int16 {
        return 42i16
    }

    func execute_i11_2(depth: Int64): Rune

    public static func transform_i11_3(depth: Int64): UInt32 {
        return 42u32
    }

    func initialize_i11_4(depth: Int64): Int16 {
        return 42i16
    }

    func convert_i11_5(depth: Int64): Rune
}

@mfunc_868621
public func gfunc_818378(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v12211753: Bool = false
    let v11411265: String = "hello world"
}

internal func gfunc_818379(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v718388: String = "hello world"
    let v859784: Float64 = 114.514000f64
    let obj10710648 = Clazz_345430()
    obj10710648.analyze_i6_3(depth - 1i64)
    Clazz_345441.create_C3(depth - 1i64)
}

public func gfunc_818380(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
}
