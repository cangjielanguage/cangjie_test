// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: ../pick_defination.py
// EXEC: %compiler %cmp_opt %enableO2 %dumpCHIRDebug %n.cj
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_AST_CHIR.chirtxt" "Func @_CN7default6<main>Hv" | compare %f
// RUN-EXEC-PIPE-0: %run main
// ASSERT: scan-2 MultiBranch(

main() {
    let c:Int64 = 101
    let t = match (c) {
        case 101 | 102 | 103 => 
            match(c){
                case 101 => return 0
                case _ => return 2
            }
        case 104 => return 2
        case 104 => return 2
        case _ => return 2
    } 
    return t 
}
