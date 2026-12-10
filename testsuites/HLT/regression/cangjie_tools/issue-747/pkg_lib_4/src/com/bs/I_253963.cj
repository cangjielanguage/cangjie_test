/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

protected package corp::pkg_lib_4.com.bs

import corp::pkg_lib_3.com.bs.domain.gfunc_818488
import corp::pkg_lib_0.com.bs.gfunc_818415
import corp::app_1.com.bs.data.gfunc_818411
import corp::app_1.com.bs.data.gfunc_818412
import corp::pkg_lib_3.com.bs.domain.Clazz_345441
import corp::pkg_lib_3.com.bs.core.gfunc_818491
import corp::pkg_lib_1.com.bs.gfunc_818431
import corp::pkg_lib_0.com.bs.service.gfunc_818418

public interface I_253963 {
    func handleEvent_i12_0(depth: Int64): UInt8

    func query_i12_1(depth: Int64): UInt16

    func serialize_i12_2(depth: Int64): UInt16

    func convert_i12_3(depth: Int64): UInt16

    func buildResult_i12_4(depth: Int64): Int8

    public static func setValue_i12_5(depth: Int64): UInt8 {
        return 42u8
    }

    func getValue_i12_6(depth: Int64): UInt16

    public static func filter_i12_7(depth: Int64): String {
        return "hello world"
    }

    func synthesize_i12_8(depth: Int64): UInt16

    func convert_i12_9(depth: Int64): UInt8 {
        return 42u8
    }

    func serialize_i12_10(depth: Int64): String
}

public func gfunc_818495(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v727154: Bool = false
    gfunc_818491(depth - 1i64)
    gfunc_818431(depth - 1i64)
    gfunc_818418(depth - 1i64)
}

public func gfunc_818496(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v11569115: Bool = false
    gfunc_818495(depth - 1i64)
    gfunc_818488(depth - 1i64)
    gfunc_818488(depth - 1i64)
    gfunc_818412(depth - 1i64)
    gfunc_818412(depth - 1i64)
    Clazz_345441.create_C3(depth - 1i64)
}

public func gfunc_818497(depth: Int64): Unit {
    if (depth <= 0i64) {
        return
    }
    let v806757: Bool = true
    gfunc_818496(depth - 1i64)
    gfunc_818495(depth - 1i64)
    gfunc_818488(depth - 1i64)
    gfunc_818415(depth - 1i64)
    gfunc_818411(depth - 1i64)
}
