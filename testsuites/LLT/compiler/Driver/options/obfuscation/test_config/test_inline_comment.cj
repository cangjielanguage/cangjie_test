// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: inline_comment.cfg
//  EXEC: %compiler %cmp_opt %f --fobf-all --obf-config inline_comment.cfg -o %output
//  EXEC: %run %output | compare %f
// ASSERT: scan 50

public func secret(x: Int64): Int64 {
    return x + 42
}

main() {
    println(secret(8))
}
