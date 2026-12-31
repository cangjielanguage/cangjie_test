// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %cmp_opt %diag_json %n.cj 2>&1 | compare %f
// ASSERT: scan-1 "Message": "constant evaluation exceeded its recursion depth limit (65536 calls)"

// Non-terminating recursion must fail without excluding finite deep computations.
const func forever(): Int64 { forever() }
const N = forever()
main() { println(N) }
