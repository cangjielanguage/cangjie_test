// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: ../pick_defination.py
// EXEC: %compiler %cmp_opt %enableO2 %dumpCHIRDebug %n.cj
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_AST_CHIR.chirtxt" "Func @_CN7default2f1HNNY_8RGBColorE" | compare %f --assert_flag=ASSERT_F1
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_AST_CHIR.chirtxt" "Func @_CN7default2f2HNNY_8RGBColorE" | compare %f --assert_flag=ASSERT_F2
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_AST_CHIR.chirtxt" "Func @_CN7default2f3HNNY_8RGBColorE" | compare %f --assert_flag=ASSERT_F3
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_AST_CHIR.chirtxt" "Func @_CN7default2f4HNNY_8RGBColorE" | compare %f --assert_flag=ASSERT_F4
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_AST_CHIR.chirtxt" "Func @_CN7default2f5HNNat6OptionIlE" | compare %f --assert_flag=ASSERT_F5
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_AST_CHIR.chirtxt" "Func @_CN7default2f6HNNY_8RGBColorE" | compare %f --assert_flag=ASSERT_F6
// RUN-EXEC-PIPE-0: %run main
// ASSERT_F1: scan MultiBranch(
// ASSERT_F2: scan MultiBranch(
// ASSERT_F3: scan-2 MultiBranch(
// ASSERT_F4: scan-2 MultiBranch(
// ASSERT_F5: scan srcCodeIdentifier: f5
// ASSERT_F5: scan-not MultiBranch(
// ASSERT_F6: scan-3 MultiBranch(

enum RGBColor {
    | Red(Int64)  | Green(Int64, Rune) | Blue | Pink
}
func f1(rType: RGBColor): Int64 {    
    return match (rType) {
        case RGBColor.Pink => 1
        case RGBColor.Blue => 2
        case RGBColor.Blue => 3
        case _ => 4
    }
}

func f2(rType: RGBColor): Int64 {    
    return match (rType) {
        case Pink => 1
        case Blue => 2
        case Blue => 3
        case _ => 4
    }
}

func f3(rType: RGBColor): Int64 {    
    return match (rType) {
        case Red(-1) => 1
        case Red(2) => 2  
        case Red(3) => 3  
        case Red(3) => 4  
        case Red(4) => 5  
        case Red(_) => 6   
        case _ => 8
    }
}

func f4(rType: RGBColor): Int64 {    
    return match (rType) {
        case Red(-1) => 1
        case Red(2) => 2  
        case Red(3) => 3  
        case Red(4) => 4  
        case Pink => 6
        case _ => 8
    }
}

func f5(rType:Option<Int64>): Int64 {     
    return match (rType) {
        case Some(100) => 1
        case None => 2
        case _ => 3
    }
}

func f6(rType: RGBColor): Int64 {     
    return match (rType) {
        case Red(1) |Red(2) |Red(3) |Red(4) | Green(1, 'a')  => 1
        case _ => 3
    }
}

main() {
    if ( f1(Blue) != 2){
        return 1;
    }
    if ( f2(Blue) != 2 ){
        return 2;
    }
    if ( f3(Red(3)) != 3 || f3(Red(5)) != 6 || f3(Blue) != 8 ){
        return 3;
    }
    if( f4(Red(5)) != 8){
        return 4
    }
    if( f5(Some(100)) != 1){
        return 5
    }    
    if( f6(Red(2)) != 1){
        return 6
    }
    return 0
}
