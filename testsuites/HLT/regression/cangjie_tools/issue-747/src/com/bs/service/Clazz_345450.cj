/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

internal package corp::package_fuzz.com.bs.service

import corp::app_1.com.bs.Clazz_345425
import corp::package_fuzz.com.bs.service.util.Clazz_345430
import corp::package_fuzz.com.bs.service.util.Clazz_345452
import corp::pkg_lib_1.com.bs.core.Clazz_345467
import corp::pkg_lib_3.com.bs.core.Clazz_345458
import corp::pkg_lib_3.com.bs.domain.Clazz_345441
import corp::package_fuzz.com.bs.service.util.gfunc_818385
import corp::pkg_lib_0.com.bs.gfunc_818415

public class Clazz_345450 {
    public Clazz_345450() {
    }
}

public func gfunc_818381(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    gfunc_818385(depth - 1i64)
    gfunc_818415(depth - 1i64)
}
