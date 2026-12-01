// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Intent: 验证兼容目标不会改变 cjc_version 条件编译分支

// LEVEL: 0

// The compat target must not change cjc_version conditional compilation.
// EXEC:%compiler %cmp_opt %n.cj -o %output
// RUN-EXEC:%run %run_opt %output %run_args | compare %f
// EXEC:%compiler %cmp_opt --compat-version 1.3 %n.cj -o %output
// RUN-EXEC:%run %run_opt %output %run_args | compare %f
// ASSERT: scan cjc-version-new
// ASSERT: scan-not cjc-version-old

@When[cjc_version >= "0.0.1"]
func versionTag(): String {
    return "cjc-version-new"
}

@When[cjc_version < "0.0.1"]
func versionTag(): String {
    return "cjc-version-old"
}

main(): Int64 {
    println(versionTag())
    return 0
}
