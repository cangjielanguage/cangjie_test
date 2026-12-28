// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

package pkg

public class Vault {
    protected var pin: Int64 = 1234
    protected func getPin(): Int64 { pin }
    protected init() {}
}

public open class Base {
    protected func read(): Int64 { 1 }
}
