// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package pc

public let g: Int64 = { =>
    const K: Int64 = 10
    K
}()

public class Sample {
    public static let shared: Int64 = { =>
        const SharedValue: Int64 = 20
        SharedValue
    }()
    public let value: Int64 = { =>
        const InstanceValue: Int64 = 30
        InstanceValue
    }()
    // Cached fields assigned in init must not be treated as already initialized.
    public static let staticOther: Int64
    public let other: Int64

    static init() { staticOther = 40 }
    public init() { other = 2 }
}

public func lambdaDefault(a!: Int64 = { =>
    const K: Int64 = 10
    K
}()): Int64 { a }

public func conditionalDefault(a!: Int64 = if (true) {
    const K: Int64 = 10
    K
} else { 1 }): Int64 { a }
