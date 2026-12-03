// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: ../pick_defination.py
// EXEC: %compiler %cmp_opt %enableO2 %dumpCHIRDebug %n.cj
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_AST_CHIR.chirtxt" "Func @_CN7default1fHNNY_8RGBColorE" | compare %f
// RUN-EXEC-PIPE-0: %run main
// ASSERT: scan-3 MultiBranch(

enum RGBColor {
    | Red(Int64)  | Green(Int64, Rune) | Blue(UInt64)| Pink
}

func f(rType: RGBColor): Int64 {    
    return match (rType) {
        case Red(-1) => 1
        case Red(_) => 2 
        case Green(1, r'a') =>  3
        case Green(_, r'b') =>  4
        case Green(1, _) =>  5
        case Green(_, _) =>  6
        case Blue(_) =>  7 
        case Pink => 8
    }
}

main() {
    if( f(Red(-3)) != 2){
        return 1
    }
    if( f(Green(3,r'b')) != 4){
        return 2
    }
    if( f(Green(1,r'a')) != 3 ){
        return 3
    }    
    if( f(Green(3,r'a')) != 6 ){
        return 4
    } 
    if( f(Blue(3)) != 7 ) {
        return 5
    }
    return 0
}
