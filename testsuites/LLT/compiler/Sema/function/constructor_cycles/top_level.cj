// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: helper.cj
// EXEC-PIPE-1: %compiler %cmp_opt %f helper.cj -o %output 2>&1 | compare %f
// EXEC-PIPE-1: %compiler %cmp_opt helper.cj %f -o %output 2>&1 | compare %f
// ASSERT: scan error: recursive constructor calling detected
// ASSERT: scan helper.cj

class C {
    let value = make()
    init() {}
}

main() {}
