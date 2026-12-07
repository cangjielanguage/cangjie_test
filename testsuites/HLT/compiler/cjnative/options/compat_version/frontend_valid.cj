// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Intent: 验证 cjc-frontend 同样接受合法兼容版本

// LEVEL: 0

// cjc-frontend also accepts the option.
// EXEC-PIPE: %compiler_frontend %cmp_opt_frontend -Woff unused --compat-version 1.3 %f 2>&1 | compare %f
// ASSERT: scan-not error

main() {
    return 0
}
