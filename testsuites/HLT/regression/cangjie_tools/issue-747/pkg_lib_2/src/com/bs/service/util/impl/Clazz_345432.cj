/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

internal package corp::pkg_lib_2.com.bs.service.util.impl

import corp::app_1.com.bs.Clazz_345425
import corp::pkg_lib_1.com.bs.core.Clazz_345467
internal import corp::pkg_lib_2.com.bs.service.Clazz_345459
import corp::pkg_lib_3.com.bs.core.Clazz_345458
import corp::pkg_lib_3.com.bs.domain.Clazz_345441
import corp::pkg_lib_3.com.bs.core.Clazz_345458
import corp::pkg_lib_3.com.bs.domain.Clazz_345441
import corp::app_1.com.bs.data.gfunc_818411
import corp::pkg_lib_2.com.bs.gfunc_818462
import corp::pkg_lib_3.com.bs.domain.gfunc_818488
import corp::pkg_lib_0.com.bs.gfunc_818415
import corp::pkg_lib_3.com.bs.service.gfunc_818476

public open class Clazz_345432 {
    public Clazz_345432() {
    }
}

func gfunc_818465(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v727380: String = "hello world"
    let obj8012183 = Clazz_345458()
    obj8012183.calculate_i7_1(depth - 1i64)
    Clazz_345441.create_C3(depth - 1i64)
    obj8012183.compare_i1_1(depth - 1i64)
    Clazz_345441.create_C3(depth - 1i64)
    Clazz_345441.create_C3(depth - 1i64)
    obj8012183.compute_i7_0(depth - 1i64)
}

public func gfunc_818466(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v829853: Bool = true
    Clazz_345441.create_C3(depth - 1i64)
}

internal func gfunc_818467(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    gfunc_818465(depth - 1i64)
    gfunc_818411(depth - 1i64)
    gfunc_818462(depth - 1i64)
    gfunc_818488(depth - 1i64)
    gfunc_818415(depth - 1i64)
    gfunc_818476(depth - 1i64)
    gfunc_818465(depth - 1i64)
}
