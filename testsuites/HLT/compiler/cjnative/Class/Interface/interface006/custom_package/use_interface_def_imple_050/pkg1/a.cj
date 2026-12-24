/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

package pkg1

public interface faterInterface<T> {
    prop b1: Int64 {
        get() {
            1
        }
    }
}

public interface MyInterface<T> <: faterInterface<T> {
    prop b2: Int64 {
        get() {
            2
        }
    }
}

public enum myEnum<T> <: MyInterface<Int64> {
    A
}
