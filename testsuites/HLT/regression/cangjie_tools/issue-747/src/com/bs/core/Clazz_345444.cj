/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

internal package corp::package_fuzz.com.bs.core

import corp::app_1.com.bs.Clazz_345425
import corp::pkg_lib_1.com.bs.core.Clazz_345467
import corp::pkg_lib_3.com.bs.core.Clazz_345458
import corp::pkg_lib_3.com.bs.domain.Clazz_345441
import corp::pkg_macro_1.mfunc_868620
import corp::pkg_lib_3.com.bs.domain.gfunc_818490
import corp::pkg_lib_0.com.bs.service.gfunc_818418
import corp::pkg_lib_3.com.bs.domain.gfunc_818488
import corp::pkg_lib_3.com.bs.service.gfunc_818476
import corp::pkg_lib_1.com.bs.gfunc_818435
import corp::pkg_lib_3.com.bs.domain.Clazz_345441
import corp::pkg_lib_3.com.bs.core.Clazz_345458

internal class Clazz_345444 {
    internal Clazz_345444() {
    }
}

@mfunc_868620[cfg]
public func gfunc_818401(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    gfunc_818490(depth - 1i64)
    gfunc_818418(depth - 1i64)
    gfunc_818488(depth - 1i64)
    gfunc_818397(depth - 1i64)
    gfunc_818476(depth - 1i64)
    gfunc_818435(depth - 1i64)
    Clazz_345460.create_C22(depth - 1i64)
    Clazz_345441.create_C3(depth - 1i64)
    let obj104114113 = Clazz_345458()
    obj104114113.compare_i1_1(depth - 1i64)
    let obj8211470 = Clazz_345451()
    obj8211470.execute_i7_9(depth - 1i64)
    obj8211470.execute_i7_9(depth - 1i64)
}
