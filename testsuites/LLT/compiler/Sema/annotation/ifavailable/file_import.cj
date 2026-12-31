// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: level_syscap_check/canIUse.cj level_syscap_check/device_info.cj private_imports.cj shared_imports.cj
// EXEC: %compiler %cmp_opt %compile_lib_opt canIUse.cj -o canIUse.%middle
// EXEC: %compiler %cmp_opt %compile_lib_opt device_info.cj -o device_info.%middle
// EXEC-PIPE-1: %compiler %cmp_opt private_imports.cj %f %compile_lib_opt -o test.%middle 2>&1 | compare %f
// EXEC: %compiler %cmp_opt shared_imports.cj %f canIUse.%middle device_info.%middle --cfg=APILevel_level=0 -o %output
// ASSERT: scan import 'ohos.base' to use the 'IfAvailable' expression
// ASSERT: scan import 'ohos.device_info' to use the 'IfAvailable' expression

main() {
    @IfAvailable(syscap: "camera", { => println(1) }, { => println(0) })
    @IfAvailable(level: 19, { => println(1) }, { => println(0) })
}
