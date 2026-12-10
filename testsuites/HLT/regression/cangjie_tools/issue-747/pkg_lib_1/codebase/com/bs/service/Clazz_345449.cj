/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

internal package corp::pkg_lib_1.com.bs.service

import corp::pkg_macro_0.mfunc_868616
import corp::app_1.com.bs.Clazz_345425
import corp::pkg_lib_1.com.bs.core.Clazz_345467
import corp::pkg_lib_1.com.bs.domain.Clazz_345429
import corp::app_1.com.bs.data.gfunc_818411
import corp::app_1.com.bs.data.gfunc_818412
import corp::pkg_lib_1.com.bs.domain.gfunc_818456

public class Clazz_345449 {
    public Clazz_345449() {
    }
    public open func execute_i3_0(depth: Int64): Int64 {
        if (depth <= 0i64) {
            return 114514i64
        }
        let v1169084: Int64 = 114514i64
        this.buildResult_i3_8(depth - 1i64)
        this.query_i3_10(depth - 1i64)
        this.query_i3_3(depth - 1i64)
        this.convert_i3_6(depth - 1i64)
        return 114514i64
    }

    public open func compare_i3_2(depth: Int64): Int64 {
        if (depth <= 0i64) {
            return 114514i64
        }
        this.convert_i3_6(depth - 1i64)
        this.execute_i3_0(depth - 1i64)
        this.query_i3_10(depth - 1i64)
        this.convert_i3_6(depth - 1i64)
        this.execute_i3_0(depth - 1i64)
        this.convert_i3_6(depth - 1i64)
        this.buildResult_i3_8(depth - 1i64)
        this.execute_i3_0(depth - 1i64)
        this.query_i3_10(depth - 1i64)
        this.execute_i3_0(depth - 1i64)
        return 114514i64
    }

    public open func query_i3_3(depth: Int64): UInt16 {
        if (depth <= 0i64) {
            return 42u16
        }
        let v9071119: Float64 = 114.514000f64
        let v1127180: Bool = false
        this.resolve_i3_9(depth - 1i64)
        this.query_i3_10(depth - 1i64)
        this.query_i3_10(depth - 1i64)
        this.query_i3_10(depth - 1i64)
        return 42u16
    }

    @mfunc_868616[true]
    public open func convert_i3_6(depth: Int64): Int64 {
        if (depth <= 0i64) {
            return 114514i64
        }
        this.execute_i3_0(depth - 1i64)
        this.query_i3_10(depth - 1i64)
        this.execute_i3_0(depth - 1i64)
        return 114514i64
    }

    public open func buildResult_i3_8(depth: Int64): Int64 {
        if (depth <= 0i64) {
            return 114514i64
        }
        let v725270: Int64 = 114514i64
        let v81107117: Float64 = 114.514000f64
        this.resolve_i3_9(depth - 1i64)
        this.resolve_i3_9(depth - 1i64)
        this.execute_i3_0(depth - 1i64)
        this.query_i3_10(depth - 1i64)
        this.query_i3_3(depth - 1i64)
        this.query_i3_3(depth - 1i64)
        this.resolve_i3_9(depth - 1i64)
        this.query_i3_10(depth - 1i64)
        this.query_i3_3(depth - 1i64)
        this.query_i3_10(depth - 1i64)
        this.query_i3_10(depth - 1i64)
        return 114514i64
    }

    public open func resolve_i3_9(depth: Int64): Int64 {
        if (depth <= 0i64) {
            return 114514i64
        }
        let v7610767: Bool = false
        let v8957102: Bool = true
        this.convert_i3_6(depth - 1i64)
        this.query_i3_10(depth - 1i64)
        this.compare_i3_2(depth - 1i64)
        this.compare_i3_2(depth - 1i64)
        this.execute_i3_0(depth - 1i64)
        this.convert_i3_6(depth - 1i64)
        this.query_i3_3(depth - 1i64)
        this.execute_i3_0(depth - 1i64)
        this.execute_i3_0(depth - 1i64)
        this.query_i3_10(depth - 1i64)
        this.execute_i3_0(depth - 1i64)
        this.buildResult_i3_8(depth - 1i64)
        this.execute_i3_0(depth - 1i64)
        return 114514i64
    }

    public open func query_i3_10(depth: Int64): Int64 {
        if (depth <= 0i64) {
            return 114514i64
        }
        this.convert_i3_6(depth - 1i64)
        this.convert_i3_6(depth - 1i64)
        this.compare_i3_2(depth - 1i64)
        this.execute_i3_0(depth - 1i64)
        this.query_i3_3(depth - 1i64)
        this.convert_i3_6(depth - 1i64)
        this.query_i3_3(depth - 1i64)
        return 114514i64
    }
}

public func gfunc_818439(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v12111368: String = "hello world"
    let v8111748: Int64 = 114514i64
    gfunc_818411(depth - 1i64)
    gfunc_818412(depth - 1i64)
    gfunc_818440(depth - 1i64)
    gfunc_818411(depth - 1i64)
    gfunc_818456(depth - 1i64)
}

public func gfunc_818440(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v6512176: Int64 = 114514i64
}
