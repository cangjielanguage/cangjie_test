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
    | Red  | Green | Blue | Yellow
}

main() {
    let c = RGBColor.Green 
    let cs = match (c) { 
        case Green => "Green1"  
        case Blue  => "Blue" 
        case Green => "Green2"  
        case _  => " red or Yellow "
    }
    print(cs)
    if(cs == "Green1"){
        return 0
    }
    return 1
}
