/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

package corp::pkg_lib_1.com.bs

import corp::pkg_lib_1.com.bs.service.Clazz_345449
private import corp::pkg_lib_1.com.bs.service.gfunc_818440

protected enum Enu_669515 {
    | Ctor_8511211774(Enu_669514)
    | Ctor_89706772(Enu_669514)
    | Ctor_1221185683

    protected static func mefn_10886109110(depth: Int64): String {
        return "hello world"
    }

    protected func mefn_8110110949(depth: Int64): Float64 {
        return 114.514000f64
    }
}

protected func Enu_669515_match_test(value: Enu_669515): Float64 {
    match (value) {
        case Enu_669515.Ctor_8511211774(mc_0) => 114.514000f64

        case Enu_669515.Ctor_89706772(mc_0) => 114.514000f64

        case Enu_669515.Ctor_1221185683 => 114.514000f64

        case _ => 114.514000f64
    }
}

public func gfunc_818435(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let obj12097109 = Clazz_345449()
    obj12097109.resolve_i3_9(depth - 1i64)
}

protected func gfunc_818436(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v7411855: Int64 = 114514i64
    gfunc_818440(depth - 1i64)
}
