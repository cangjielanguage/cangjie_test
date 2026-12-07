// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: ../pick_defination.py
// EXEC: %compiler %cmp_opt %enableO2 %dumpCHIRDebug %n.cj
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_AST_CHIR.chirtxt" "Func @_CN7default3fi8Ha" | compare %f --assert_flag=ASSERT_FI8
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_AST_CHIR.chirtxt" "Func @_CN7default4fi16Hs" | compare %f --assert_flag=ASSERT_FI16
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_AST_CHIR.chirtxt" "Func @_CN7default4fi32Hi" | compare %f --assert_flag=ASSERT_FI32
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_AST_CHIR.chirtxt" "Func @_CN7default4fi64Hl" | compare %f --assert_flag=ASSERT_FI64
// RUN-EXEC-PIPE-0: %run main
// ASSERT_FI8: scan MultiBranch(
// ASSERT_FI16: scan MultiBranch(
// ASSERT_FI32: scan MultiBranch(
// ASSERT_FI64: scan MultiBranch(

func fi8(c:Int8){
  let cs = match (c) { 
        case 1 | -2 | 2 => 1  
        case 5 | 2 => 2
        case _  => 3  
        case 6  => 4
    }
    return cs
}

func fi16(c:Int16){
  let cs = match (c) { 
        case 1 | -2 | 2 => 1  
        case 5 | 2 => 2
        case _  => 3  
        case 6  => 4
    }
    return cs
}

func fi32(c:Int32){
  let cs = match (c) { 
        case 1 | -2 | 2 => 1  
        case 5 | 2 => 2
        case _  => 3  
        case 6  => 4
    }
    return cs
}

func fi64(c:Int64){
  let cs = match (c) { 
        case 1 | -2 | 2 => 1  
        case 5 | 2 => 2
        case _  => 3  
        case 6  => 4
    }
    return cs
}

main() {
    let i8:Int8 = -2
    let i16:Int16 = -2
    let i32:Int32 = -2
    let i64:Int64 = -2
    if(fi8(i8) == 1 && fi16(i16) == 1 && fi32(i32) == 1 && fi64(i64) == 1){
        return 0
    }
    return 1
}
