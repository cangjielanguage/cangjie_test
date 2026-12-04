// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: ../pick_defination.py
// EXEC: %compiler %cmp_opt %enableO2 %dumpCHIRDebug %n.cj
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_AST_CHIR.chirtxt" "Func @_CN7default2f0HNNY_8RGBColorE" | compare %f --assert_flag=ASSERT_F0
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_AST_CHIR.chirtxt" "Func @_CN7default1fHNNY_8RGBColorE" | compare %f --assert_flag=ASSERT_F
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_AST_CHIR.chirtxt" "Func @_CN7default2f1HNNY_8RGBColorE" | compare %f --assert_flag=ASSERT_F1
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_AST_CHIR.chirtxt" "Func @_CN7default2f2HNNY_8RGBColorE" | compare %f --assert_flag=ASSERT_F2
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_AST_CHIR.chirtxt" "Func @_CN7default2f3HNNY_8RGBColorE" | compare %f --assert_flag=ASSERT_F3
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_AST_CHIR.chirtxt" "Func @_CN7default2f5HNNY_8RGBColorE" | compare %f --assert_flag=ASSERT_F5
// RUN-EXEC-PIPE-0: %run main
// ASSERT_F0: scan srcCodeIdentifier: f0
// ASSERT_F0: scan-not MultiBranch(
// ASSERT_F: scan srcCodeIdentifier: f
// ASSERT_F: scan-not MultiBranch(
// ASSERT_F1: scan srcCodeIdentifier: f1
// ASSERT_F1: scan-not MultiBranch(
// ASSERT_F2: scan srcCodeIdentifier: f2
// ASSERT_F2: scan-not MultiBranch(
// ASSERT_F3: scan srcCodeIdentifier: f3
// ASSERT_F3: scan-not MultiBranch(
// ASSERT_F5: scan srcCodeIdentifier: f5
// ASSERT_F5: scan-not MultiBranch(

func f0(rType: RGBColor): Int64 {
    return match (rType) {
        case _ => 3
    }
}

enum RGBColor {
    | Red((Int64,Int64))  | Green(String, Int64) | Blue(Int64, Int64)| Pink(Int64)
}

func f(rType: RGBColor): Int64 {    
    return match (rType) {
        case Red((1,1)) => 1
        case Green("abc", 1) => 2
        case Blue(3,3) => 3
        case _ => 6
    }
}

func f1(rType: RGBColor): Int64 {    
    return match (rType) {
        case Blue(_,1) =>  3
        case x =>  8 // not support binding pattern
    }
}

func f2(rType: RGBColor): Int64 {    
    return match (rType) {
        case Blue(x,1) =>  3 // not support binding pattern
        case _ =>  8 
    }
}

func f3(rType: RGBColor): Int64 {    
    return match (rType) {
        case Pink(p) where p > 1 => 1
        case Blue(_,1) =>  3
        case _ =>  8 
    }
}

func f5(rType: RGBColor): Int64 {    
    return match (rType) { 
        case _ =>  8 
    }
}

main() {
    if ( f(Red((1,2))) != 6){
        return 1;
    }
    if ( f(Green("abc", 2)) != 6){
        return 2;
    }
    if( f(Blue(1,2)) != 6) {
        return 3
    }
    if( f(Pink(-1)) != 6) {
        return 4
    }    
    if( f1(Pink(2)) != 8) {
        return 5
    }      
    if( f5(Pink(2)) != 8) {
        return 5
    }       
    return 0
}
