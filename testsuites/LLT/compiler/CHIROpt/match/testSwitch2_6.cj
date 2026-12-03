// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: ../pick_defination.py
// EXEC: %compiler %cmp_opt %enableO2 %dumpCHIRDebug %n.cj
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_AST_CHIR.chirtxt" "Func @_CN7default2f1HNNY_8RGBColorE" | compare %f
// RUN-EXEC-PIPE-0: %run main
// ASSERT: scan-3 MultiBranch(

enum RGBColor {
    | Red(Int64)  | Green(Int64, Rune) | Blue(UInt64)| Pink
}

func f1(rType: RGBColor): Int64 {    
    return match (rType) { 
        case Red(-1) => 1
        case Red(2) => 2  
        case Green(1, r'a') =>  3
        case Green(1, r'b') =>  4
        case Green(2, _) =>  5   
        case Pink => 6
        case _ => 8
    }
}

main() {
    if( f1(Red(-3)) != 8 ) {
        return 1
    }    
    if( f1(Green(1,r'a')) != 3 ) {
        return 2
    }    
    if( f1(Green(2,r'a')) != 5 ) {
        return 3
    } 
    if( f1(Pink) != 6 ) {
        return 4
    }         
    return 0
}
