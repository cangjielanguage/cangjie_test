/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

internal package corp::pkg_lib_1.com.bs.service.util.config

import corp::app_1.com.bs.Clazz_345425
import corp::pkg_lib_1.com.bs.core.Clazz_345467
import corp::pkg_lib_1.com.bs.domain.Clazz_345429
import corp::pkg_lib_1.com.bs.service.Clazz_345449
import corp::pkg_lib_1.com.bs.domain.gfunc_818457
import corp::pkg_lib_1.com.bs.gfunc_818433

public class Clazz_345446 {
    public Clazz_345446() {
    }
}

public func gfunc_818447(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v7753107: Bool = false
    let v857256: Bool = false
    gfunc_818448(depth - 1i64)
    gfunc_818457(depth - 1i64)
    gfunc_818433(depth - 1i64)
    gfunc_818433(depth - 1i64)
}

internal func gfunc_818448(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v10411784: Int64 = 114514i64
    let obj10811497 = Clazz_345436(114514i64, 114514i64)
    obj10811497.convert_i3_6(depth - 1i64)
    Clazz_345428.create_O0(depth - 1i64)
    obj10811497.analyze_i3_4(depth - 1i64)
}
