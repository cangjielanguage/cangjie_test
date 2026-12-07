// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: ../pick_defination.py
// EXEC: %compiler %cmp_opt %enableO2 %dumpCHIRDebug %n.cj
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_AST_CHIR.chirtxt" "Func @_CN7default1fHc" | compare %f
// RUN-EXEC-PIPE-0: %run main
// ASSERT: scan MultiBranch(

func f(c:Rune){
  let cs = match (c) { 
        case r'a' | r'b' | r'b' => 1  
        case r'c' | r'b' => 2
        case _  => 3  
        case r'd'  => 4
    }
    return cs
}

main() {
    let c = r'a'
    if(f(c) == 1){
        return 0
    }
    return 1
}
