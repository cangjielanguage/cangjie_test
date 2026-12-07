// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: ../pick_defination.py
// EXEC: %compiler %cmp_opt %enableO2 %dumpCHIRDebug %n.cj
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_AST_CHIR.chirtxt" "Func @_CN7default3fu8Hh" | compare %f --assert_flag=ASSERT_FU8
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_AST_CHIR.chirtxt" "Func @_CN7default4fu16Ht" | compare %f --assert_flag=ASSERT_FU16
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_AST_CHIR.chirtxt" "Func @_CN7default4fu32Hj" | compare %f --assert_flag=ASSERT_FU32
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_AST_CHIR.chirtxt" "Func @_CN7default4fu64Hm" | compare %f --assert_flag=ASSERT_FU64
// RUN-EXEC-PIPE-0: %run main
// ASSERT_FU8: scan MultiBranch(
// ASSERT_FU16: scan MultiBranch(
// ASSERT_FU32: scan MultiBranch(
// ASSERT_FU64: scan MultiBranch(

func fu8(c:UInt8){
  let cs = match (c) { 
        case 1 | 2 | 2 => 1  
        case 5 | 2 => 2
        case _  => 3  
        case 6  => 4
    }
    return cs
}

func fu16(c:UInt16){
  let cs = match (c) { 
        case 1 | 2 | 2 => 1  
        case 5 | 2 => 2
        case _  => 3  
        case 6  => 4
    }
    return cs
}

func fu32(c:UInt32){
  let cs = match (c) { 
        case 1 | 2 | 2 => 1  
        case 5 | 2 => 2
        case _  => 3  
        case 6  => 4
    }
    return cs
}

func fu64(c:UInt64){
  let cs = match (c) { 
        case 1 | 2 | 2 => 1  
        case 5 | 2 => 2
        case _  => 3  
        case 6  => 4
    }
    return cs
}

main() {
    let u8:UInt8 = 2
    let u16:UInt16 = 2
    let u32:UInt32 = 2
    let u64:UInt64 = 2
    if(fu8(u8) == 1 && fu16(u16) == 1 && fu32(u32) == 1 && fu64(u64) == 1){
        return 0
    }
    return 1
}
