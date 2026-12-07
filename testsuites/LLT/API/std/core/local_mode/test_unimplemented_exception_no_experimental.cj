/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// LEVEL: 0
// ERRCHECK: %compiler %cmp_opt %f -o %output
//
// 覆盖设计项（LM-DOC-20260910）：T433——不开实验性特性时，被 @When[local_mode_api == "on"]
// 门控的 UnimplementedException 类型不可见，编译报未声明。

main(): Int64 {
    try {
        throw UnimplementedException()
    } catch (e: UnimplementedException) {
    }
    return 0
}

/* SCAN
error: undeclared type name 'UnimplementedException'
  ==> test_unimplemented_exception_no_experimental.cj:17:17:
   | 
17 |     } catch (e: UnimplementedException) {
   |                 ^ 
   | 

error: undeclared identifier 'UnimplementedException'
  ==> test_unimplemented_exception_no_experimental.cj:16:15:
   | 
16 |         throw UnimplementedException()
   |               ^ 
   | 

2 errors generated, 2 errors printed.
*/
