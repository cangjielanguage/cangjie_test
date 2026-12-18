// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: %n.py
// EXEC: %compiler %incrementalCompile %cmp_opt %f -o %output
// EXEC: %python %n.py %output plain
// EXEC: %compiler %incrementalCompile %cmp_opt --fobf-string %f -o %output
// (Linux) EXEC: cat .cached/*.log | compare %f
// EXEC: %python %n.py %output obfuscated
// EXEC: %compiler %incrementalCompile %cmp_opt --fobf-string --obf-seed 123 %f -o %output
// EXEC: %python %n.py %output obfuscated
// EXEC: %compiler %incrementalCompile %cmp_opt %f -o %output
// EXEC: %python %n.py %output plain

main(): Unit { println("SECRET_STR_12345") }

// ASSERT: scan enable obfuscation, roll back to full compilation
