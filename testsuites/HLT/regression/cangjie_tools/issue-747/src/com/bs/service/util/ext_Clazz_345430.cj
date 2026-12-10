/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

internal package corp::package_fuzz.com.bs.service.util

extend Clazz_345430 {
    public func extm_368351(depth: Int64): Unit {
        if (depth <= 0i64) {
            return
        }
        let v1155254: Int64 = 114514i64
        let obj817282 = Clazz_345452(Rune(82))
        obj817282.setValue_i7_7(depth - 1i64)
        this.getValue_i6_2(depth - 1i64)
        obj817282.execute_i7_9(depth - 1i64)
        obj817282.compute_i7_0(depth - 1i64)
        obj817282.evaluate_i7_5(depth - 1i64)
        obj817282.buildResult_i2_2(depth - 1i64)
        this.initialize_i10_2(depth - 1i64)
        this.getValue_i6_2(depth - 1i64)
        obj817282.synthesize_i10_3(depth - 1i64)
        this.initialize_i10_2(depth - 1i64)
        obj817282.setValue_i7_7(depth - 1i64)
        this.getValue_i6_4(depth - 1i64)
        obj817282.buildResult_i1_3(depth - 1i64)
    }
    private static func extm_368352(depth: Int64): Unit {
        if (depth <= 0i64) {
            return
        }
        let v1097990: Bool = true
        let obj1207288 = Clazz_345452(Rune(82))
        obj1207288.initialize_i10_2(depth - 1i64)
        obj1207288.setValue_i1_0(depth - 1i64)
        obj1207288.synthesize_i10_3(depth - 1i64)
        obj1207288.setValue_i7_7(depth - 1i64)
        obj1207288.synthesize_i10_3(depth - 1i64)
        obj1207288.query_i2_3(depth - 1i64)
        obj1207288.initialize_i10_2(depth - 1i64)
    }
}
