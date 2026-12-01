// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Intent: 验证 joined 负值是格式非法，而非缺值

// LEVEL: 0

// A negative joined value is a malformed version, not a missing value.
// EXEC-PIPE-1: %compiler %cmp_opt --compat-version=-1.3 %f -o %output 2>&1 | compare %f
// ASSERT: scan invalid compat version, supported compatible versions: [1.3]
// ASSERT: scan-not invalid value

main() {
    return 0
}
