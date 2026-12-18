// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: %n.old.cj %n.new.cj ../Cache/NoChange.expect
// EXEC: %mkdir %n.libout
// EXEC: %cpfile %n.old.cj %n.lib.cj
// EXEC: %compiler %incrementalCompile %cmp_opt -O2 --output-type=staticlib %n.lib.cj -o liblibA.%lib_extension --output-dir %n.libout
// EXEC: %compiler %incrementalCompile %cmp_opt -O2 --import-path %n.libout -L %n.libout -llibA %f -o %output
// EXEC: %cpfile %n.new.cj %n.lib.cj
// EXEC: %compiler %incrementalCompile %cmp_opt -O2 --output-type=staticlib %n.lib.cj -o liblibA.%lib_extension --output-dir %n.libout
// EXEC: %compiler %incrementalCompile %cmp_opt -O2 --import-path %n.libout -L %n.libout -llibA %f -o %output
// EXEC: %run %run_opt %output %run_args | compare %f
// EXEC: %compiler %incrementalCompile %cmp_opt -O2 --import-path %n.libout -L %n.libout -llibA %f -o %output
// EXEC: %run %run_opt %output %run_args | compare %f
// EXEC: cat .cached/*.log | compare NoChange.expect

package appB
import libA.*
public func callF2(): Int64 { S().f2() }
main() { println(callF2()) }

// ASSERT: scan 99
