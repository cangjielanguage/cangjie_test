/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

protected package corp::pkg_lib_3.com.bs.service.util

import corp::pkg_lib_3.com.bs.gfunc_818473
import corp::pkg_lib_3.com.bs.domain.gfunc_818490
import corp::pkg_lib_1.com.bs.gfunc_818431

public interface I_253964 {
    public static func transform_i13_0(depth: Int64): Int64 {
        return 114514i64
    }

    func buildResult_i13_1(depth: Int64): UInt64

    func evaluate_i13_2(depth: Int64): UInt16

    func resolve_i13_3(depth: Int64): UInt16

    public static func execute_i13_4(depth: Int64): Int16 {
        return 42i16
    }

    public static func handleEvent_i13_5(depth: Int64): Int32 {
        return 42i32
    }

    func synthesize_i13_6(depth: Int64): UInt16

    func resolve_i13_7(depth: Int64): String

    func compute_i13_8(depth: Int64): UInt8

    func finalize_i13_9(depth: Int64): UInt32
}

internal func gfunc_818479(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v11810898: Float64 = 114.514000f64
    gfunc_818473(depth - 1i64)
    gfunc_818490(depth - 1i64)
    gfunc_818480(depth - 1i64)
    gfunc_818431(depth - 1i64)
}

protected func gfunc_818480(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
}
