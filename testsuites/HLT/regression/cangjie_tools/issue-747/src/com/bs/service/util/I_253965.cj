/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

internal package corp::package_fuzz.com.bs.service.util

import corp::pkg_macro_1.mfunc_868620
import corp::package_fuzz.com.bs.service.util.impl.gfunc_818389
import corp::pkg_lib_1.com.bs.gfunc_818431

internal interface I_253965 {
    func serialize_i14_0(depth: Int64): Float64

    public static func initialize_i14_1(depth: Int64): UInt32 {
        return 42u32
    }

    func synthesize_i14_2(depth: Int64): UInt8 {
        return 42u8
    }

    func calculate_i14_3(depth: Int64): Unit

    public static func fetch_i14_4(depth: Int64): UInt32 {
        return 42u32
    }
}

@mfunc_868620[cfg]
internal func gfunc_818382(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v1137497: String = "hello world"
    let v7098101: String = "hello world"
    gfunc_818383(depth - 1i64)
    gfunc_818389(depth - 1i64)
}

protected func gfunc_818383(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v668197: Bool = true
}

public func gfunc_818384(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v1005072: Int64 = 114514i64
    let v8155120: Bool = false
    gfunc_818431(depth - 1i64)
    gfunc_818386(depth - 1i64)
    gfunc_818383(depth - 1i64)
    gfunc_818385(depth - 1i64)
}
