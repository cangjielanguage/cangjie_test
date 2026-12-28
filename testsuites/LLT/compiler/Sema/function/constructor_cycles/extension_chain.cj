// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan error: recursive constructor calling detected
// ASSERT: scan note: depends on

class C {
    let value = ({ => C.build() })()
    init() {}
}

extend C {
    static func build(): C { Factory.make() }
}

class Factory {
    static func make(): C { C() }
}

main() {}
