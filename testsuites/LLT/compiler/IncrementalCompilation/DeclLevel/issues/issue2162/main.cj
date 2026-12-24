// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: defs.cj change1.cj change2.cj
// EXEC: %compiler %incrementalCompile %compile_lib_opt defs.cj change1.cj -o libpc.%middle
// EXEC: %rmfile change1.cj
// EXEC: %move change2.cj change1.cj
// EXEC: %compiler %incrementalCompile %compile_lib_opt defs.cj change1.cj -o libpc.%middle
// EXEC: %compiler %cmp_opt %enableO2 %f libpc.%middle -o %output
// EXEC: (cat .cached/*.log && %run %run_opt %output %run_args 2>&1) | compare %f
// ASSERT: scan incremental sema
// ASSERT: scan 10 20 30 2 10 10
// ASSERT: scan assigned=2,40

import pc.*

main() {
    let sample = Sample()
    println("${g} ${Sample.shared} ${sample.value} ${unrelated()} ${lambdaDefault()} ${conditionalDefault()}")
    println("assigned=${sample.other},${Sample.staticOther}")
}
