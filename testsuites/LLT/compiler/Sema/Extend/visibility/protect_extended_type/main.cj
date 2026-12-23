// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: pkg
// EXEC: %compiler %cmp_opt %compile_lib_opt pkg/pkg.cj -o pkg.%middle
// EXEC-PIPE-1: %compiler %cmp_opt %f pkg.%middle -o %output 2>&1 | compare %f

import pkg.*

extend Vault {
    public static func make(): Vault { Vault() }
    public func read(): Int64 { this.pin }
    public func write() { this.pin = 1 }
    public func call(): Int64 { this.getPin() }
}

extend Base {
    public func call(): Int64 { read() }
}

main() {}

// ASSERT: scan no matching constructor for call 'Vault'
// ASSERT: scan-2 can not access field 'pin'
// ASSERT: scan no matching function declaration for function call 'getPin'
// ASSERT: scan undeclared identifier 'read'
