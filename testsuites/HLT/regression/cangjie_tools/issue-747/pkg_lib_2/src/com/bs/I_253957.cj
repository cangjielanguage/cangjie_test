/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

internal package corp::pkg_lib_2.com.bs

import corp::app_1.com.bs.data.gfunc_818412
import corp::pkg_lib_2.com.bs.web.gfunc_818469
import corp::pkg_lib_2.com.bs.core.gfunc_818471
import corp::pkg_lib_1.com.bs.gfunc_818435

interface I_253957 {
    func update_i6_0(depth: Int64): Int64

    public static func resolve_i6_1(depth: Int64): Float32 {
        return 3.140000f32
    }

    func getValue_i6_2(depth: Int64): Float64

    func analyze_i6_3(depth: Int64): Int32 {
        return 42i32
    }

    func getValue_i6_4(depth: Int64): Unit

    public static func filter_i6_5(depth: Int64): Unit {
    }

    func serialize_i6_6(depth: Int64): Int64
}

internal func gfunc_818462(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    gfunc_818412(depth - 1i64)
    gfunc_818469(depth - 1i64)
    gfunc_818471(depth - 1i64)
    gfunc_818471(depth - 1i64)
    gfunc_818412(depth - 1i64)
    gfunc_818435(depth - 1i64)
    gfunc_818471(depth - 1i64)
}
