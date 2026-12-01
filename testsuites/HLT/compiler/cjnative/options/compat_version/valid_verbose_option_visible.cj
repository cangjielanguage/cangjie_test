// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Intent: 验证 -V 输出显示兼容选项已传到前端

// LEVEL: 0

// `-V` must show that the compatibility option is forwarded to the frontend.
// EXEC-PIPE: %compiler -V %cmp_opt --compat-version 1.3 %f -o %output 2>&1 | compare %f
// ASSERT: scan --compat-version

main() {
    println("compat ok")
    return 0
}
