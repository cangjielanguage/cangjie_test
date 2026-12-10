/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

internal package corp::package_fuzz.com.bs.core

import corp::pkg_macro_0.mfunc_868617

protected enum Clazz_345461 {
    | Ctor_807311156(Float64, Float64)
    | Ctor_113688578
    | Ctor_10610684107(Float64, Float64)

    protected static func mefn_7711552114(depth: Int64): String {
        return "hello world"
    }

    protected func mefn_108687089(depth: Int64): Float64 {
        return 114.514000f64
    }
}

protected func Clazz_345461_match_test(value: Clazz_345461): Int64 {
    match (value) {
        case Clazz_345461.Ctor_807311156(mc_0, mc_1) where mc_0 > 0.0 => 114514i64

        case Clazz_345461.Ctor_807311156(mc_0, mc_1) => 114514i64

        case Clazz_345461.Ctor_10610684107(mc_0, mc_1) where mc_0 > 0.0 => 114514i64

        case Clazz_345461.Ctor_10610684107(mc_0, mc_1) => 114514i64

        case Clazz_345461.Ctor_113688578 => 114514i64

        case _ => 114514i64
    }
}

protected func gfunc_818397(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v11383118: Bool = true
}

@mfunc_868617
private func gfunc_818398(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v7448113: Bool = true
    let v11888110: Float64 = 114.514000f64
}
