// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: low.cj middle.cj bridge.cj
// EXEC: %compiler %cmp_opt %compile_lib_opt --import-path . low.cj -o libm.low.%middle
// EXEC: %compiler %cmp_opt %compile_lib_opt --import-path . middle.cj -o libm.c.%middle
// EXEC: %compiler %cmp_opt %compile_lib_opt --import-path . bridge.cj -o libm.c.bridge.%middle
// EXEC-PIPE-1: %compiler %cmp_opt %noColor --import-path . %f 2>&1 | compare %f
// ASSERT: scan undeclared identifier 'zf'

package m.peer

import m.c.bridge.*

// The bridge can access zf as a child of m.c, but cannot re-export it at protected level.
main() { zf() }
