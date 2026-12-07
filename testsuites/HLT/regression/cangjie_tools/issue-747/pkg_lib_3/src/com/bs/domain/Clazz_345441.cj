/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

package corp::pkg_lib_3.com.bs.domain

import corp::pkg_macro_0.mfunc_868616
import corp::app_1.com.bs.Clazz_345425
import corp::pkg_lib_1.com.bs.core.Clazz_345467
import corp::pkg_lib_3.com.bs.Clazz_345443
import corp::pkg_lib_3.com.bs.core.Clazz_345458
import corp::pkg_lib_3.com.bs.service.Clazz_345434
import corp::pkg_lib_3.com.bs.service.gfunc_818476
import corp::app_1.com.bs.data.gfunc_818412
import corp::pkg_lib_3.com.bs.service.gfunc_818474
import corp::pkg_lib_3.com.bs.core.Clazz_345458
import corp::pkg_lib_3.com.bs.service.Clazz_345434

@mfunc_868616[cfg]
public class Clazz_345441 {
    public Clazz_345441() {
    }
    public static func create_C3(depth: Int64): Int64 {
        if (depth <= 0i64) {
            return 114514i64
        }
        let v657255: Bool = false
        let v8111248: Float64 = 114.514000f64
        let obj10577122 = Clazz_345443()
        obj10577122.getValue_i6_2(depth - 1i64)
        let obj8111487 = Clazz_345434()
        obj8111487.initialize_i10_2(depth - 1i64)
        let obj1096682 = Clazz_345458()
        obj1096682.calculate_i7_1(depth - 1i64)
        obj1096682.compute_i7_0(depth - 1i64)
        obj1096682.setValue_i1_0(depth - 1i64)
        Clazz_345434.create_O6(depth - 1i64)
        obj1096682.synthesize_i10_3(depth - 1i64)
        obj10577122.synthesize_i10_3(depth - 1i64)
        return 114514i64
    }
}

public func gfunc_818490(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v10949115: Bool = false
    let v8911578: String = "hello world"
    gfunc_818476(depth - 1i64)
    gfunc_818412(depth - 1i64)
    gfunc_818487(depth - 1i64)
    gfunc_818474(depth - 1i64)
    let obj11497105 = Clazz_345458()
    obj11497105.analyze_i10_1(depth - 1i64)
    Clazz_345441.create_C3(depth - 1i64)
    obj11497105.serialize_i14_0(depth - 1i64)
    Clazz_345441.create_C3(depth - 1i64)
    Clazz_345434.create_O6(depth - 1i64)
}
