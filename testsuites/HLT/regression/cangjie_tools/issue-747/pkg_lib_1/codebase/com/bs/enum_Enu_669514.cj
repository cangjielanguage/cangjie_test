/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

package corp::pkg_lib_1.com.bs

import corp::pkg_lib_1.com.bs.service.gfunc_818439
import corp::pkg_lib_1.com.bs.domain.gfunc_818457

public enum Enu_669514 {
    | Ctor_66819885(Bool, Bool)

    public func mefn_102797990(depth: Int64): Float64 {
        return 114.514000f64
    }

    public func mefn_11081102106(depth: Int64): String {
        return "hello world"
    }
}

public func Enu_669514_match_test(value: Enu_669514): Int64 {
    match (value) {
        case Enu_669514.Ctor_66819885(mc_0, mc_1) where mc_0 => 114514i64

        case Enu_669514.Ctor_66819885(mc_0, mc_1) => 114514i64

        case _ => 114514i64
    }
}

private func gfunc_818432(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v10812054: String = "hello world"
    gfunc_818439(depth - 1i64)
    gfunc_818437(depth - 1i64)
    gfunc_818457(depth - 1i64)
    gfunc_818436(depth - 1i64)
}

protected func gfunc_818433(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
}

func gfunc_818434(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v1115050: Bool = true
    let v10510953: String = "hello world"
}
