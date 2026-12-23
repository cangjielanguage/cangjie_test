// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package generic_lib

public interface I {
    static func f(): Int64
}

public open class C<T> where T <: I {
    public static func read(): Int64 {
        T.f()
    }
}

public class Impl <: I {
    public static func f(): Int64 {
        42
    }
}
