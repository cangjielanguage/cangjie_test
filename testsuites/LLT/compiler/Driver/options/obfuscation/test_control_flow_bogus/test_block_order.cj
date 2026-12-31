// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: check_block_order.py
//  EXEC: %compiler %cmp_opt %f -j0 --save-temps . -o base.out
//  EXEC: %llvmDissembler %n.opt.bc -o base.ll
//  EXEC: %compiler %cmp_opt %f -j0 --save-temps . --fobf-cf-bogus --obf-seed 0 -o obf.out
//  EXEC: %llvmDissembler %n.opt.bc -o obf.ll
//  EXEC: %python check_block_order.py base.ll obf.ll

func branchy(x: Int64): Int64 {
    var acc = 0
    if (x > 10) { acc += 1 } else { acc += 2 }
    if (x > 20) { acc += 3 } else { acc += 4 }
    if (x > 30) { acc += 5 } else { acc += 6 }
    if (x > 40) { acc += 7 } else { acc += 8 }
    return acc
}

main(args: Array<String>) {
    println(branchy(args.size * 15))
}
