/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

package corp::pkg_lib_1.com.bs

import corp::pkg_lib_1.com.bs.service.gfunc_818440
import corp::pkg_lib_1.com.bs.domain.gfunc_818456
import corp::pkg_lib_1.com.bs.domain.gfunc_818457
import corp::pkg_lib_1.com.bs.service.Clazz_345449

protected enum Enu_669516 {
    | Ctor_11812010469(Enu_669514, Int64)

    protected func mefn_7111650121(depth: Int64): Int64 {
        return 114514i64
    }

    protected static func mefn_987957104(depth: Int64): Int64 {
        return 114514i64
    }
}

protected func Enu_669516_match_test(value: Enu_669516): Unit {
    match (value) {
        case Enu_669516.Ctor_11812010469(mc_0, mc_1) => "matched Enu_669516.Ctor_11812010469"

        case _ => "other"
    }
}

protected func gfunc_818437(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    gfunc_818436(depth - 1i64)
    gfunc_818434(depth - 1i64)
    gfunc_818440(depth - 1i64)
    gfunc_818456(depth - 1i64)
    gfunc_818435(depth - 1i64)
    gfunc_818457(depth - 1i64)
    gfunc_818436(depth - 1i64)
    gfunc_818436(depth - 1i64)
    let obj12057118 = Clazz_345449()
    obj12057118.compare_i3_2(depth - 1i64)
}
