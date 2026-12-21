// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: ./pkga.cj
// EXEC: %compiler %cmp_opt %compile_lib_opt pkga.cj -o pkga.%middle
// ERRCHECK: %compiler %cmp_opt %diag_json pkga.%middle %f -o %output

import pkga

main() {
    let h = pkga.Hidden()
    println(h.v)
    let s = pkga.S()
    println(s.v)
    let a: pkga.PublicAlias = pkga.Pub()
    println(a.v)
}

// ASSERT: scan no matching constructor for call 'Hidden'
// ASSERT: scan no matching constructor for call 'S'
// ASSERT: scan can not access field 'PublicAlias'
// ASSERT: scan "Errors": 5
