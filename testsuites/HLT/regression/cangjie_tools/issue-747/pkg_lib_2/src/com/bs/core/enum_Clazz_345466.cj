/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

internal package corp::pkg_lib_2.com.bs.core

import corp::app_1.com.bs.data.gfunc_818412
import corp::pkg_lib_3.com.bs.domain.gfunc_818490
import corp::app_1.com.bs.data.gfunc_818411
import corp::pkg_lib_0.com.bs.gfunc_818415

public enum Clazz_345466 {
    | Ctor_101495269
}

public func Clazz_345466_match_test(value: Clazz_345466): String {
    match (value) {
        case Clazz_345466.Ctor_101495269 => "hello world"

        case _ => "hello world"
    }
}

public func gfunc_818471(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v7583101: Float64 = 114.514000f64
    let v121111103: String = "hello world"
    gfunc_818412(depth - 1i64)
    gfunc_818490(depth - 1i64)
    gfunc_818411(depth - 1i64)
    gfunc_818415(depth - 1i64)
    gfunc_818490(depth - 1i64)
    gfunc_818415(depth - 1i64)
    gfunc_818472(depth - 1i64)
}

protected func gfunc_818472(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v1135148: Bool = false
    let v67105105: Int64 = 114514i64
}
