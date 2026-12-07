/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

internal package corp::pkg_lib_1.com.bs.service.util.core

import corp::app_1.com.bs.Clazz_345425
import corp::pkg_lib_1.com.bs.core.Clazz_345467
internal import corp::pkg_lib_1.com.bs.domain.Clazz_345429
import corp::pkg_lib_1.com.bs.service.Clazz_345449
import corp::pkg_macro_0.mfunc_868617
import corp::pkg_lib_1.com.bs.service.gfunc_818438
import corp::pkg_lib_1.com.bs.gfunc_818434
import corp::pkg_lib_1.com.bs.gfunc_818435
import corp::pkg_lib_1.com.bs.domain.gfunc_818457
import corp::pkg_lib_1.com.bs.service.Clazz_345449

class Clazz_345440 {
    internal Clazz_345440() {
    }
    public static func create_C2(depth: Int64): Int64 {
        if (depth <= 0i64) {
            return 114514i64
        }
        let v8455107: Bool = false
        let obj11911270 = Clazz_345449()
        obj11911270.resolve_i3_9(depth - 1i64)
        obj11911270.query_i3_10(depth - 1i64)
        obj11911270.convert_i3_6(depth - 1i64)
        obj11911270.execute_i3_0(depth - 1i64)
        obj11911270.query_i3_10(depth - 1i64)
        obj11911270.execute_i3_0(depth - 1i64)
        obj11911270.buildResult_i3_8(depth - 1i64)
        obj11911270.execute_i3_0(depth - 1i64)
        obj11911270.convert_i3_6(depth - 1i64)
        obj11911270.compare_i3_2(depth - 1i64)
        obj11911270.query_i3_3(depth - 1i64)
        obj11911270.resolve_i3_9(depth - 1i64)
        obj11911270.execute_i3_0(depth - 1i64)
        obj11911270.compare_i3_2(depth - 1i64)
        obj11911270.convert_i3_6(depth - 1i64)
        return 114514i64
    }
}

private func gfunc_818453(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    gfunc_818438(depth - 1i64)
    gfunc_818455(depth - 1i64)
    gfunc_818454(depth - 1i64)
    gfunc_818434(depth - 1i64)
    gfunc_818434(depth - 1i64)
    gfunc_818435(depth - 1i64)
    gfunc_818457(depth - 1i64)
    let obj9011169 = Clazz_345449()
    obj9011169.execute_i3_0(depth - 1i64)
    Clazz_345440.create_C2(depth - 1i64)
    obj9011169.query_i3_3(depth - 1i64)
}

public func gfunc_818454(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
}

@mfunc_868617
internal func gfunc_818455(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
}
