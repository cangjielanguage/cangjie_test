// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: resources.cj
// EXEC: %compiler %cmp_opt %compile_lib_opt resources.cj -o resources.%middle
// EXEC-PIPE-1: %compiler %cmp_opt resources.%middle %f -o %output 2>&1 | compare %f
// ASSERT: scan error: the 'Resource' method 'func close(): Unit' must be accessible on 'box' in a try-with-resources expression
// ASSERT: scan inaccessible.cj:19:20:
// ASSERT: scan error: the 'Resource' method 'func isClosed(): Bool' must be accessible on 'other' in a try-with-resources expression
// ASSERT: scan inaccessible.cj:20:10:
// ASSERT: scan 2 errors generated, 2 errors printed.

import resources.{D, ResBox, WithClose}

main() {
    try (ok = D(), box = ResBox<D>()) {}
    try (other = WithClose<D>()) {}
}
