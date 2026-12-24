// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
//  EXEC-PIPE: %compiler %cmp_opt %f -o %output --fobf-all --fno-obf-layout 2>&1 | compare %f
//  ASSERT: regex-not only when layout obfuscation is enabled

main() {
    return 0
}
