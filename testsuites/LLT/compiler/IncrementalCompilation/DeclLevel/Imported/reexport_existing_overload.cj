// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: %n.old.cj %n.new.cj %n.origin.cj ../Cache/Incr.expect ../Cache/NoChange.expect
// EXEC: %mkdir %n.libout
// EXEC: %cpfile %n.old.cj %n.bridge.cj
// EXEC: %compiler %incrementalCompile %cmp_opt --output-type=staticlib %n.origin.cj -o libb.%lib_extension --output-dir %n.libout
// EXEC: %compiler %incrementalCompile %cmp_opt --import-path %n.libout --output-type=staticlib %n.bridge.cj -o liba.%lib_extension --output-dir %n.libout
// EXEC: %compiler %incrementalCompile %cmp_opt --import-path %n.libout -L %n.libout -la -lb %f -o %output
// EXEC: %cpfile %n.new.cj %n.bridge.cj
// EXEC: %compiler %incrementalCompile %cmp_opt --import-path %n.libout --output-type=staticlib %n.bridge.cj -o liba.%lib_extension --output-dir %n.libout
// EXEC: %compiler %incrementalCompile %cmp_opt --import-path %n.libout -L %n.libout -la -lb %f -o %output
// EXEC: cat .cached/*.log | compare Incr.expect
// EXEC: %run %run_opt %output %run_args | compare %f
// EXEC: %compiler %incrementalCompile %cmp_opt --import-path %n.libout -L %n.libout -la -lb %f -o %output
// EXEC: cat .cached/*.log | compare NoChange.expect
// EXEC: %run %run_opt %output %run_args | compare %f

package c
import a.chosen
main() { println(chosen(9)) }

// ASSERT: scan 99
