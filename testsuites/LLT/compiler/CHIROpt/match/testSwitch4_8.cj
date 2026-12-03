// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: ../pick_defination.py
// EXEC: %compiler %cmp_opt %enableO2 %dumpCHIRDebug %n.cj
// EXEC: %python pick_defination.py "default_CHIR/[0-9]*_AST_CHIR.chirtxt" "Func @_CN7default6<main>Hv" | compare %f
// RUN-EXEC-PIPE-0: %run main
// ASSERT: scan srcCodeIdentifier: main
// ASSERT: scan-not MultiBranch(

main() {
    let Int64_MIN_VALUE: Int64 = -0x8000000000000000
    let c:Int64 = Int64_MIN_VALUE
    var data1: Int64 = Int64_MIN_VALUE + 1;
    var data2: Int64 = Int64_MIN_VALUE + 2;
    let t = match (c) {
        case data1 => return 0
        case data2 => return 1
        case Int64_MIN_VALUE => 2
        case _ => return 3
    } 
    return t 
}
