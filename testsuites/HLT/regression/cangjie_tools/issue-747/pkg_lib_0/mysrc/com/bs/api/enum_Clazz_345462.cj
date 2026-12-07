/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

package corp::pkg_lib_0.com.bs.api

import corp::pkg_lib_3.com.bs.domain.Clazz_345441
import corp::pkg_lib_3.com.bs.core.Clazz_345458

internal enum Clazz_345462 {
    | Ctor_858856119
    | Ctor_8010310457(Float64)
}

internal func Clazz_345462_match_test(value: Clazz_345462): Bool {
    match (value) {
        case Clazz_345462.Ctor_8010310457(mc_0) => false

        case Clazz_345462.Ctor_858856119 => false

        case _ => false
    }
}

protected func gfunc_818427(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
}

internal func gfunc_818428(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v675153: Bool = false
    Clazz_345441.create_C3(depth - 1i64)
    let obj1009066 = Clazz_345457(42i16, Rune(82))
    obj1009066.execute_i11_2(depth - 1i64)
    obj1009066.initialize_i11_4(depth - 1i64)
    let obj778253 = Clazz_345458()
    obj778253.setValue_i1_0(depth - 1i64)
    obj778253.update_i7_10(depth - 1i64)
    obj778253.synthesize_i10_3(depth - 1i64)
    obj778253.synthesize_i10_3(depth - 1i64)
    obj778253.update_i7_10(depth - 1i64)
}
