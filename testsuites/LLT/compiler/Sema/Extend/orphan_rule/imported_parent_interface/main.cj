// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: mylib.cj
// EXEC: %compiler %cmp_opt %compile_lib_opt mylib.cj -o mylib.%middle
// EXEC-PIPE-1: %compiler %cmp_opt %f mylib.%middle -o %output 2>&1 | compare %f
// ASSERT: scan error: primitive type 'Int64' cannot extend imported interface
// ASSERT: scan used external interface: Interface-SI
// ASSERT: scan error: imported type 'Item' cannot extend imported interface
// ASSERT: scan used external interface: Interface-Parent
// ASSERT: scan 2 errors generated, 2 errors printed.

package client

import mylib.*

extend Int64 <: SI {}
extend Item <: Parent {}

main() {}
