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

enum RGBColor {
    | Red  | Green | Blue | Yellow | Pink
}
main() {
    let c = RGBColor.Pink 
    let cs = match (c) { 
        case Green | Red | Red => " Green or red  "  
        case Blue | Red => "Blue"
        case Yellow | Pink => "Yellow or Pink"
        case Blue | Pink => "error" 
    }
    if(cs == "Yellow or Pink"){
        return 0
    }
    return 1
}
