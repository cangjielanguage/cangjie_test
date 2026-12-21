/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

package varray_source

public func build(base: Int64): Int64 {
    try {
        let values = VArray<Int64, $3>({ i =>
            if (i == base) {
                throw Exception("initializer failed")
            }
            base + i
        })
        values[2]
    } catch (_: Exception) {
        -1
    }
}
