// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: lib.cj
// EXEC: %compiler %cmp_opt %compile_lib_opt lib.cj -o lib.%middle
// EXEC-PIPE-1: %compiler %cmp_opt lib.%middle %f -o %output 2>&1 | compare %f
// ASSERT: scan error: the 'Resource' method 'func close(): Unit' must be accessible on 'x' in a try-with-resources expression
// ASSERT: scan 1 error generated, 1 error printed.

import lib.D

main() {
    try (x = D()) {}
}
