// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: ../pick_defination.py
// EXEC: %compiler %cmp_opt %enableO2 %dumpCHIRDebug %n.cj
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_AST_CHIR.chirtxt" "Func @_CN7default4test1fHNNY_8RGBColorE" | compare %f
// RUN-EXEC-PIPE-0: %run main
// ASSERT: scan MultiBranch(

enum RGBColor {
    | Red  | Green | Blue 
}

public class test{ 
    static func f(rType: RGBColor): Int64 {    
        return match (rType) {
            case Red => 1
            case Green =>  2
            case Blue =>  3
        }  
    }
}
 
main() {
    if(test.f(Red) == 1){
        return 0
    }
    return 1
}
