/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

internal package corp::pkg_lib_3.com.bs.service.util.config.impl

import corp::pkg_lib_3.com.bs.service.Clazz_345434
import corp::pkg_lib_3.com.bs.core.Clazz_345458
import corp::pkg_lib_3.com.bs.domain.Clazz_345441
import corp::pkg_lib_3.com.bs.Clazz_345443
import corp::pkg_lib_1.com.bs.gfunc_818435
import corp::pkg_lib_3.com.bs.service.gfunc_818475
import corp::pkg_lib_3.com.bs.service.gfunc_818474
import corp::pkg_lib_3.com.bs.domain.gfunc_818488
import corp::app_1.com.bs.data.gfunc_818411

internal enum Enu_669518 {
    | Ctor_72897388(Float64, Float64)
    | Ctor_118738984
}

internal func Enu_669518_match_test(value: Enu_669518): Unit {
    match (value) {
        case Enu_669518.Ctor_72897388(mc_0, mc_1) => "matched Enu_669518.Ctor_72897388"

        case Enu_669518.Ctor_118738984 => "matched Enu_669518.Ctor_118738984"

        case _ => "other"
    }
}

public func gfunc_818481(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let obj877984 = Clazz_345434()
    obj877984.compute_i7_0(depth - 1i64)
    let obj80120104 = Clazz_345458()
    obj80120104.compare_i1_1(depth - 1i64)
    Clazz_345441.create_C3(depth - 1i64)
    obj80120104.update_i7_10(depth - 1i64)
    let obj97113118 = Clazz_345443()
    obj97113118.synthesize_i10_3(depth - 1i64)
    Clazz_345441.create_C3(depth - 1i64)
    obj80120104.update_i7_10(depth - 1i64)
    Clazz_345441.create_C3(depth - 1i64)
}

func gfunc_818482(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v11311197: String = "hello world"
    let v9011352: Float64 = 114.514000f64
    gfunc_818411(depth - 1i64)
    let obj77121121 = Clazz_345443()
    obj77121121.analyze_i6_3(depth - 1i64)
    Clazz_345434.create_O6(depth - 1i64)
    Clazz_345434.create_O6(depth - 1i64)
    obj77121121.getValue_i6_2(depth - 1i64)
    obj77121121.compute_i10_0(depth - 1i64)
    obj77121121.analyze_i6_3(depth - 1i64)
    let obj12010450 = Clazz_345458()
    obj12010450.checkState_i7_4(depth - 1i64)
    let obj1044890 = Clazz_345434()
    obj1044890.process_i7_3(depth - 1i64)
    Clazz_345434.create_O6(depth - 1i64)
    obj12010450.serialize_i14_0(depth - 1i64)
}

public func gfunc_818483(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v10870104: Bool = false
    gfunc_818435(depth - 1i64)
    gfunc_818485(depth - 1i64)
    gfunc_818475(depth - 1i64)
    gfunc_818482(depth - 1i64)
    gfunc_818474(depth - 1i64)
    gfunc_818488(depth - 1i64)
}
