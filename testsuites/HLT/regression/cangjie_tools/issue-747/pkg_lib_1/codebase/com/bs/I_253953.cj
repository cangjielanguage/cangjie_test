/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

package corp::pkg_lib_1.com.bs

import corp::app_1.com.bs.data.gfunc_818412
import corp::pkg_lib_1.com.bs.service.gfunc_818440

internal interface I_253953 {
    public static func buildResult_i2_0(depth: Int64): Int8 {
        return 42i8
    }

    func setValue_i2_1(depth: Int64): Unit

    func buildResult_i2_2(depth: Int64): Float64

    func query_i2_3(depth: Int64): Float64
}

public func gfunc_818431(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v82103120: Int64 = 114514i64
    let v111100101: Bool = false
    gfunc_818412(depth - 1i64)
    gfunc_818440(depth - 1i64)
}
