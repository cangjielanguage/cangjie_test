/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

protected package corp::pkg_lib_0.com.bs.service.util.core

import corp::pkg_macro_0.mfunc_868618
import corp::pkg_lib_1.com.bs.gfunc_818431
import corp::pkg_lib_3.com.bs.domain.gfunc_818490
import corp::pkg_lib_0.com.bs.api.gfunc_818427
import corp::pkg_lib_3.com.bs.service.gfunc_818476
import corp::pkg_lib_0.com.bs.gfunc_818415
import corp::pkg_lib_3.com.bs.domain.Clazz_345441
import corp::pkg_lib_3.com.bs.core.Clazz_345458
import corp::app_1.com.bs.data.gfunc_818411
import corp::pkg_lib_3.com.bs.domain.gfunc_818488

protected enum Enu_669517 {
    | Ctor_1141015279(Int64, String)

    protected static func mefn_10910782118(depth: Int64): Float64 {
        return 114.514000f64
    }
}

protected func Enu_669517_match_test(value: Enu_669517): Unit {
    match (value) {
        case Enu_669517.Ctor_1141015279(mc_0, mc_1) where mc_0 > 0 => "matched Enu_669517.Ctor_1141015279"

        case Enu_669517.Ctor_1141015279(mc_0, mc_1) => "matched Enu_669517.Ctor_1141015279"

        case _ => "other"
    }
}

public func gfunc_818424(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v875749: String = "hello world"
    let v848066: String = "hello world"
    gfunc_818431(depth - 1i64)
    gfunc_818490(depth - 1i64)
    gfunc_818427(depth - 1i64)
    gfunc_818476(depth - 1i64)
    gfunc_818415(depth - 1i64)
    gfunc_818425(depth - 1i64)
    Clazz_345441.create_C3(depth - 1i64)
    Clazz_345441.create_C3(depth - 1i64)
    Clazz_345441.create_C3(depth - 1i64)
    let obj106114115 = Clazz_345458()
    obj106114115.analyze_i10_1(depth - 1i64)
}

@mfunc_868618["v"]
protected func gfunc_818425(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v12111057: Int64 = 114514i64
    gfunc_818490(depth - 1i64)
    gfunc_818411(depth - 1i64)
    gfunc_818488(depth - 1i64)
}

private func gfunc_818426(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v10710748: Float64 = 114.514000f64
    let v12056117: Float64 = 114.514000f64
}
