// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

//  EXEC: %compiler %cmp_opt --fno-obf-string -g 2>&1 | compare %f
//  ASSERT: regex-not warning.*?: Obfuscation options should be used without '-g' or debugging may not work properly.

main() {
    return 0
}
