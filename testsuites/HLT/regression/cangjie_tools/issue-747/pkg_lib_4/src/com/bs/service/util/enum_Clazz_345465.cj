/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

internal package corp::pkg_lib_4.com.bs.service.util

import corp::pkg_lib_4.com.bs.gfunc_818496
import corp::pkg_lib_4.com.bs.data.gfunc_818510
import corp::pkg_lib_1.com.bs.gfunc_818435
import corp::pkg_lib_4.com.bs.gfunc_818493
import corp::pkg_lib_4.com.bs.data.Clazz_345471
import corp::pkg_lib_3.com.bs.core.Clazz_345458
import corp::pkg_lib_3.com.bs.domain.Clazz_345441
import corp::pkg_lib_4.com.bs.domain.Clazz_345431
import corp::pkg_lib_1.com.bs.gfunc_818431
import corp::app_1.com.bs.data.gfunc_818412

internal enum Clazz_345465 {
    | Ctor_7211190109
    | Ctor_1066511380(Float64)

    internal static func mefn_1195656117(depth: Int64): Bool {
        return true
    }

    internal func mefn_757811785(depth: Int64): Int64 {
        return 114514i64
    }
}

internal func Clazz_345465_match_test(value: Clazz_345465): Unit {
    match (value) {
        case Clazz_345465.Ctor_1066511380(mc_0) => "matched Clazz_345465.Ctor_1066511380"

        case Clazz_345465.Ctor_7211190109 => "matched Clazz_345465.Ctor_7211190109"

        case _ => "other"
    }
}

protected func gfunc_818506(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    gfunc_818431(depth - 1i64)
    gfunc_818412(depth - 1i64)
    gfunc_818493(depth - 1i64)
}

public func gfunc_818507(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v1197086: Bool = false
    let v7712254: Bool = false
    gfunc_818496(depth - 1i64)
    gfunc_818510(depth - 1i64)
    gfunc_818435(depth - 1i64)
    gfunc_818510(depth - 1i64)
    gfunc_818496(depth - 1i64)
    gfunc_818493(depth - 1i64)
    let obj11711057 = Clazz_345471()
    obj11711057.goo(depth - 1i64)
    let obj6872122 = Clazz_345458()
    obj6872122.compare_i1_1(depth - 1i64)
    Clazz_345441.create_C3(depth - 1i64)
    obj11711057.goo(depth - 1i64)
    let obj107121113 = Clazz_345431()
    obj107121113.compute_i10_0(depth - 1i64)
    obj11711057.goo(depth - 1i64)
    obj107121113.getValue_i6_2(depth - 1i64)
}
