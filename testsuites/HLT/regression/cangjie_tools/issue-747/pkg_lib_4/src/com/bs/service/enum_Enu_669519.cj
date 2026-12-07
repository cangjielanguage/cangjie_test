/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

protected package corp::pkg_lib_4.com.bs.service

import corp::pkg_lib_3.com.bs.core.gfunc_818491
import corp::pkg_lib_4.com.bs.gfunc_818496
import corp::pkg_lib_3.com.bs.domain.gfunc_818488
import corp::pkg_lib_4.com.bs.domain.gfunc_818508
import corp::pkg_lib_4.com.bs.gfunc_818495
import corp::pkg_lib_1.com.bs.gfunc_818435
import corp::pkg_lib_4.com.bs.gfunc_818492
import corp::pkg_lib_3.com.bs.service.gfunc_818476
import corp::pkg_lib_0.com.bs.gfunc_818415
import corp::pkg_lib_4.com.bs.domain.Clazz_345431
import corp::pkg_lib_3.com.bs.domain.Clazz_345441
import corp::pkg_lib_4.com.bs.service.util.gfunc_818507
import corp::pkg_lib_3.com.bs.core.Clazz_345458

public enum Enu_669519 {
    | Ctor_86566879(Bool, Int64)
    | Ctor_77655567

    public func mefn_726581114(depth: Int64): Bool {
        return false
    }
}

public func Enu_669519_match_test(value: Enu_669519): Unit {
    match (value) {
        case Enu_669519.Ctor_86566879(mc_0, mc_1) => "matched Enu_669519.Ctor_86566879"

        case Enu_669519.Ctor_77655567 => "matched Enu_669519.Ctor_77655567"

        case _ => "other"
    }
}

protected func gfunc_818504(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    gfunc_818496(depth - 1i64)
    gfunc_818415(depth - 1i64)
    gfunc_818507(depth - 1i64)
    gfunc_818502(depth - 1i64)
    gfunc_818492(depth - 1i64)
    gfunc_818502(depth - 1i64)
    let obj1198077 = Clazz_345458()
    obj1198077.compute_i7_0(depth - 1i64)
}

internal func gfunc_818505(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v847769: Int64 = 114514i64
    let v11411857: Bool = true
    gfunc_818491(depth - 1i64)
    gfunc_818496(depth - 1i64)
    gfunc_818488(depth - 1i64)
    gfunc_818508(depth - 1i64)
    gfunc_818495(depth - 1i64)
    gfunc_818435(depth - 1i64)
    gfunc_818492(depth - 1i64)
    gfunc_818476(depth - 1i64)
    gfunc_818491(depth - 1i64)
    gfunc_818415(depth - 1i64)
    Clazz_345431.create_O3(depth - 1i64)
    Clazz_345431.create_O3(depth - 1i64)
    Clazz_345441.create_C3(depth - 1i64)
    Clazz_345441.create_C3(depth - 1i64)
    Clazz_345441.create_C3(depth - 1i64)
}
