/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

protected package corp::pkg_lib_4.com.bs.service

import corp::pkg_lib_4.com.bs.gfunc_818492
import corp::pkg_lib_3.com.bs.domain.gfunc_818488
import corp::pkg_lib_3.com.bs.service.gfunc_818476
import corp::pkg_lib_4.com.bs.gfunc_818493
import corp::pkg_lib_4.com.bs.service.util.gfunc_818507
import corp::pkg_lib_1.com.bs.gfunc_818431
import corp::pkg_lib_4.com.bs.domain.gfunc_818508
import corp::pkg_lib_4.com.bs.data.gfunc_818510
import corp::pkg_lib_3.com.bs.domain.Clazz_345441
import corp::pkg_lib_4.com.bs.domain.Clazz_345431

internal interface I_253954 {
    func execute_i3_0(depth: Int64): Int64

    func resolve_i3_1(depth: Int64): Int64

    func compare_i3_2(depth: Int64): Int64

    func query_i3_3(depth: Int64): UInt16

    func analyze_i3_4(depth: Int64): String

    func calculate_i3_5(depth: Int64): UInt32

    func convert_i3_6(depth: Int64): Int64

    public static func resolve_i3_7(depth: Int64): Int16 {
        return 42i16
    }

    func buildResult_i3_8(depth: Int64): Int64

    func resolve_i3_9(depth: Int64): Int64

    func query_i3_10(depth: Int64): Int64
}

private func gfunc_818501(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v7166118: Bool = false
    let v7711482: String = "hello world"
    Clazz_345441.create_C3(depth - 1i64)
    let obj7810549 = Clazz_345431()
    obj7810549.analyze_i10_1(depth - 1i64)
}

protected func gfunc_818502(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v1188867: Int64 = 114514i64
    gfunc_818492(depth - 1i64)
    gfunc_818488(depth - 1i64)
    gfunc_818476(depth - 1i64)
    gfunc_818493(depth - 1i64)
    gfunc_818507(depth - 1i64)
    gfunc_818431(depth - 1i64)
    gfunc_818508(depth - 1i64)
    gfunc_818510(depth - 1i64)
    gfunc_818488(depth - 1i64)
}

internal func gfunc_818503(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v11410269: Float64 = 114.514000f64
    gfunc_818498(depth - 1i64)
}
