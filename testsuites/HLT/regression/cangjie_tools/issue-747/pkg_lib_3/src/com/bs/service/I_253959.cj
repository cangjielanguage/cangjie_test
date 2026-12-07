/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

package corp::pkg_lib_3.com.bs.service

import corp::pkg_macro_0.mfunc_868617
import corp::app_1.com.bs.data.gfunc_818412

@mfunc_868617
protected interface I_253959 {
    func validate_i8_0(depth: Int64): Bool

    func update_i8_1(depth: Int64): Int8

    public static func serialize_i8_2(depth: Int64): Float32 {
        return 3.140000f32
    }

    func handleEvent_i8_3(depth: Int64): Int8
}

protected func gfunc_818474(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
}

internal func gfunc_818475(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v10049116: Float64 = 114.514000f64
    gfunc_818474(depth - 1i64)
    gfunc_818477(depth - 1i64)
    gfunc_818476(depth - 1i64)
    gfunc_818474(depth - 1i64)
    let obj698571 = Clazz_345434()
    obj698571.serialize_i14_0(depth - 1i64)
    obj698571.calculate_i14_3(depth - 1i64)
    obj698571.update_i7_10(depth - 1i64)
}

public func gfunc_818476(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    gfunc_818477(depth - 1i64)
    gfunc_818412(depth - 1i64)
    gfunc_818478(depth - 1i64)
}
