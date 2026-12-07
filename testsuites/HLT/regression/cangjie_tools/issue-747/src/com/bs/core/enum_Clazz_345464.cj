/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

internal package corp::package_fuzz.com.bs.core

import corp::pkg_lib_3.com.bs.domain.gfunc_818488
import corp::pkg_lib_3.com.bs.service.gfunc_818476

internal enum Clazz_345464 {
    | Ctor_11010653107

    internal func mefn_795275114(depth: Int64): Float64 {
        return 114.514000f64
    }
}

internal func Clazz_345464_match_test(value: Clazz_345464): Unit {
    match (value) {
        case Clazz_345464.Ctor_11010653107 => "matched Clazz_345464.Ctor_11010653107"

        case _ => "other"
    }
}

public func gfunc_818399(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v7582114: Int64 = 114514i64
    let v10511353: String = "hello world"
}

internal func gfunc_818400(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v11611174: String = "hello world"
    let v1118888: Bool = false
    gfunc_818399(depth - 1i64)
    gfunc_818488(depth - 1i64)
    gfunc_818476(depth - 1i64)
}
