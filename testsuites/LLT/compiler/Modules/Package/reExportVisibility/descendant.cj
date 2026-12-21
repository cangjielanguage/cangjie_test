// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: low.cj middle.cj outside.cj child.cj
// EXEC: %compiler %cmp_opt %compile_lib_opt --import-path . low.cj -o libm.low.%middle
// EXEC: %compiler %cmp_opt %compile_lib_opt --import-path . middle.cj -o libm.c.%middle
// EXEC: %compiler %cmp_opt %compile_lib_opt --import-path . outside.cj -o libb.%middle
// EXEC: %compiler %cmp_opt %compile_lib_opt --import-path . child.cj -o libm.c.sub.%middle
// EXEC: %compiler %cmp_opt %compile_lib_opt --import-path . %f -o libm.c.client.%middle

package m.c.client

import b.*
import m.c.*

public func check(): Int64 { zf() + moduleFunc() }
