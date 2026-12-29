// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: ../../../pick_defination.py querylib
// EXEC: %compiler %cmp_opt --output-type=staticlib querylib/queries.cj -o libquerylib.a
// EXEC: %compiler %cmp_opt %f -L . -lquerylib -o reference
// RUN-EXEC: %run %run_opt reference
// EXEC: %compiler %cmp_opt %enableO2 %disableFuncInlining %dumpCHIRDebug --output-type=staticlib querylib/queries.cj -o libquerylib.a
// EXEC: %python pick_defination.py libquerylib_CHIR/[0-9]*_Devirtualization.chirtxt 'Func @_CN8querylibUqueries$5probe' | compare %f
// EXEC: %compiler %cmp_opt %enableO2 %disableFuncInlining %f -L . -lquerylib -o optimized
// RUN-EXEC: %run %run_opt optimized
// ASSERT: scan Invoke(Class-_CN8querylibUqueries$1IE&->@_CN8querylibUqueries$1I7acceptsHCNat3AnyE
// ASSERT: scan-not Apply(

import querylib.*

// The separately compiled library sees Receiver<T>, whose conditional extension
// cannot yet be resolved. I.accepts is the only resolved target, but the unknown
// Receiver<T> target must keep probe's Invoke and prevent a direct Apply.
main(): Int64 {
    if (run<Int64>(1)) { return 1 }
    if (!run<Int64>("text")) { return 2 }
    return 0
}
