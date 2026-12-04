// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: ../pick_defination.py
// EXEC: %compiler %cmp_opt %enableO2 %dumpCHIRDebug %n.cj
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_AST_CHIR.chirtxt" "Func @_CN7default4test6<init>HNNY_8RGBColorE" | compare %f
// RUN-EXEC-PIPE-0: %run main
// ASSERT: scan MultiBranch(

enum RGBColor {
    | Red  | Green | Blue 
}

public class test{
    var needSwaped: Bool
    init(x:RGBColor){
        needSwaped = match (x) { 
            case Red  => false 
            case Green => true  
            case Blue  => false 
        }
    }
}

main() {
    let c = RGBColor.Green 
    var a = test(c)
    if(a.needSwaped){
        return 0 
    }
    return 1
}
