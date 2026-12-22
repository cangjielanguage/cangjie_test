// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: resources.cj
// EXEC: %compiler %cmp_opt %compile_lib_opt resources.cj -o resources.%middle
// EXEC: %compiler %cmp_opt %compile_exe_opt resources.%middle %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f

import resources.{D, ResBox, VisibleBox}

main() {
    try (a = D(), b: Resource = ResBox<D>(), c = VisibleBox<D>()) {
        println("body")
    }
    println("done")
}

/* SCAN
body
visible closed
box closed
base closed
done
*/
