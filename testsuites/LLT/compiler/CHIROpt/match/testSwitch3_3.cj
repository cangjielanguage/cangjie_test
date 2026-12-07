// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: ../pick_defination.py
// EXEC: %compiler %cmp_opt %enableO2 %dumpCHIRDebug %n.cj
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_AST_CHIR.chirtxt" "Func @_CN7default1fHNNY_8RGBColorE" | compare %f
// RUN-EXEC-PIPE-0: %run main
// ASSERT: scan MultiBranch(

enum RGBColor {
    | Red  | Green | Blue | Yellow | Pink
}

func f(c:RGBColor){
  let cs = match (c) { 
        case Green | Red | Red => " Green or red  "  
        case Blue | Red => "Blue"
        case Blue | Green => "error"
        case _  => " Pink or Yellow "  
        case Yellow  => "Yellow" 
    }
    return cs
}

main() {
    let c1 = RGBColor.Pink  
    let c2 = RGBColor.Blue  
    if(f(c1) == " Pink or Yellow " && f(c2) == "Blue"){
        return 0
    }
    return 1
}
