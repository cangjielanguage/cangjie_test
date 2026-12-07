// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %cmp_opt -Woff unused %diag_json %n.cj 2>&1 | compare %f
// ASSERT: scan-3 "Severity": "error"
// ASSERT: scan-3 "DiagKind": "sema_used_before_initialization"
// ASSERT: scan-3 "Message": "variable 'a' is used before initialization"

func foo() {
   var a : VArray<Int64, $5>
   try {
      a[1] = 1
   } catch (_) {
      println(a[1])
   } finally {
      println("${a[1]}")
   }
   println("${a[1]}")
}

main() {
    0
}

// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.
