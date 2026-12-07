/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

internal package corp::pkg_lib_0.com.bs.service.util.config.impl

internal import corp::app_1.com.bs.data.gfunc_818411
import corp::pkg_lib_0.com.bs.service.util.config.Clazz_345437
import corp::pkg_lib_3.com.bs.domain.Clazz_345441
import corp::pkg_lib_3.com.bs.core.Clazz_345458

public enum Clazz_345463 {
    | Ctor_122738185(String)
}

public func Clazz_345463_match_test(value: Clazz_345463): Unit {
    match (value) {
        case Clazz_345463.Ctor_122738185(mc_0) where mc_0 != "" => "matched Clazz_345463.Ctor_122738185"

        case Clazz_345463.Ctor_122738185(mc_0) => "matched Clazz_345463.Ctor_122738185"

        case _ => "other"
    }
}

internal func gfunc_818422(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    gfunc_818411(depth - 1i64)
    let obj1015166 = Clazz_345437(42i8)
    obj1015166.convert_i12_9(depth - 1i64)
    Clazz_345441.create_C3(depth - 1i64)
    Clazz_345441.create_C3(depth - 1i64)
    Clazz_345441.create_C3(depth - 1i64)
    let obj8410077 = Clazz_345458()
    obj8410077.update_i7_10(depth - 1i64)
    obj1015166.getValue_i6_4(depth - 1i64)
    obj1015166.evaluate_i7_5(depth - 1i64)
    obj1015166.resolve_i7_8(depth - 1i64)
    Clazz_345441.create_C3(depth - 1i64)
}

protected func gfunc_818423(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v12212165: Bool = false
    let v112114115: Float64 = 114.514000f64
    Clazz_345441.create_C3(depth - 1i64)
    let obj86107118 = Clazz_345437(42i8)
    obj86107118.serialize_i6_6(depth - 1i64)
    obj86107118.update_i7_10(depth - 1i64)
    Clazz_345441.create_C3(depth - 1i64)
}
