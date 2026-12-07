/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

package corp::pkg_lib_0.com.bs.service

import corp::pkg_lib_0.com.bs.service.util.core.gfunc_818424
import corp::pkg_lib_3.com.bs.domain.gfunc_818490
internal import corp::pkg_lib_3.com.bs.core.Clazz_345458
import corp::pkg_lib_3.com.bs.domain.Clazz_345441
import corp::pkg_lib_1.com.bs.gfunc_818431
import corp::pkg_lib_3.com.bs.core.gfunc_818491
import corp::pkg_lib_0.com.bs.api.gfunc_818427
import corp::pkg_lib_1.com.bs.gfunc_818435
import corp::app_1.com.bs.data.gfunc_818411
import corp::pkg_lib_0.com.bs.service.util.core.gfunc_818425

internal interface I_253956 {
    func compare_i5_0(depth: Int64): Bool

    func merge_i5_1(depth: Int64): String

    func process_i5_2(depth: Int64): UInt16

    func query_i5_3(depth: Int64): String

    func fetch_i5_4(depth: Int64): Int64 {
        return 114514i64
    }

    public static func update_i5_5(depth: Int64): Unit {
    }
}

protected func gfunc_818416(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v888082: Int64 = 114514i64
    gfunc_818431(depth - 1i64)
    gfunc_818491(depth - 1i64)
    gfunc_818431(depth - 1i64)
    gfunc_818427(depth - 1i64)
    gfunc_818435(depth - 1i64)
    gfunc_818411(depth - 1i64)
    gfunc_818418(depth - 1i64)
    gfunc_818425(depth - 1i64)
    gfunc_818435(depth - 1i64)
    gfunc_818491(depth - 1i64)
    let obj778265 = Clazz_345458()
    obj778265.compute_i7_0(depth - 1i64)
    obj778265.setValue_i1_0(depth - 1i64)
}

private func gfunc_818417(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    gfunc_818424(depth - 1i64)
    gfunc_818416(depth - 1i64)
    gfunc_818490(depth - 1i64)
    gfunc_818490(depth - 1i64)
    let obj1186565 = Clazz_345458()
    obj1186565.compare_i1_1(depth - 1i64)
    Clazz_345441.create_C3(depth - 1i64)
    obj1186565.checkState_i7_4(depth - 1i64)
    Clazz_345441.create_C3(depth - 1i64)
}

public func gfunc_818418(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v89105114: String = "hello world"
    let v8011057: Int64 = 114514i64
    Clazz_345441.create_C3(depth - 1i64)
    let obj11810373 = Clazz_345458()
    obj11810373.serialize_i14_0(depth - 1i64)
    Clazz_345441.create_C3(depth - 1i64)
    obj11810373.update_i7_10(depth - 1i64)
    Clazz_345441.create_C3(depth - 1i64)
    Clazz_345441.create_C3(depth - 1i64)
    obj11810373.update_i7_10(depth - 1i64)
    Clazz_345441.create_C3(depth - 1i64)
    Clazz_345441.create_C3(depth - 1i64)
    Clazz_345441.create_C3(depth - 1i64)
}
