// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan error: undeclared type name 'UndefinedType'
// ASSERT: scan 2 errors generated, 2 errors printed.

class C <: Resource {
    public func isClosed(): Bool { false }
    public func close(): UndefinedType { () }
}

main() {
    try (x = C()) {}
}
