/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

package corp::pkg_lib_0.com.bs.api

extend Clazz_345457 {
    private func extm_368353(depth: Int64): Unit {
        if (depth <= 0i64) {
            return
        }
        let v1108070: String = "hello world"
        let v10690100: Bool = false
        this.execute_i11_2(depth - 1i64)
        this.initialize_i11_4(depth - 1i64)
        this.convert_i11_5(depth - 1i64)
    }
    func extm_368354(depth: Int64): Unit {
        if (depth <= 0i64) {
            return
        }
        this.execute_i11_2(depth - 1i64)
        this.convert_i11_5(depth - 1i64)
        this.execute_i11_2(depth - 1i64)
        this.initialize_i11_4(depth - 1i64)
    }
    protected func extm_368355(depth: Int64): Unit {
        if (depth <= 0i64) {
            return
        }
        this.initialize_i11_4(depth - 1i64)
    }
    func extm_368357(depth: Int64): Unit {
        if (depth <= 0i64) {
            return
        }
        this.initialize_i11_4(depth - 1i64)
        this.convert_i11_5(depth - 1i64)
        this.merge_i11_0(depth - 1i64)
    }
    public operator func +(other: Int64): Int64 {
        let v7666122: Bool = true
        return 114514i64
    }
    public operator func /(other: Int64): Int64 {
        let v11210281: Float64 = 114.514000f64
        return 114514i64
    }
    internal static func extm_368356(depth: Int64): Unit {
        if (depth <= 0i64) {
            return
        }
    }
}
