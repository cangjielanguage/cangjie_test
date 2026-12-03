// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: ../pick_defination.py
// EXEC: %compiler %cmp_opt %enableO2 %dumpCHIRDebug %n.cj
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_AST_CHIR.chirtxt" "Func @_CN7default6<main>Hv" | compare %f
// RUN-EXEC-PIPE-0: %run main
// ASSERT: scan MultiBranch(

let g : h = i()
interface h {}
class i <: h  {}
enum s<n> {
    t | u
}

main() {
    match (match (s<Int16>.u) {
        case t =>
            ( g,true)
        case _ =>
            ( i(), true)
    }) {
        case (_ ,ai) =>
            5
        }
    return 0
}
