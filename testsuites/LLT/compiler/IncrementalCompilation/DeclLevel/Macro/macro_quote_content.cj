// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: ../Cache/NoChange.expect %n.old.cj %n.new.cj %n.splice.old.cj %n.splice.new.cj
// EXEC: %cpfile %n.old.cj %n.macro.cj
// EXEC: %compiler %incrementalCompile %cmp_opt %n.macro.cj --compile-macro --output-dir .
// EXEC: %compiler %cmp_opt --import-path . %f -o %output
// EXEC: %run %run_opt %output %run_args | compare %n.old.cj
// EXEC: %cpfile %n.new.cj %n.macro.cj
// EXEC: %compiler %incrementalCompile %cmp_opt %n.macro.cj --compile-macro --output-dir .
// EXEC: %compiler %cmp_opt --import-path . %f -o %output
// EXEC: %run %run_opt %output %run_args | compare %n.new.cj
// EXEC: %cpfile %n.splice.old.cj %n.macro.cj
// EXEC: %compiler %incrementalCompile %cmp_opt %n.macro.cj --compile-macro --output-dir .
// EXEC: %compiler %cmp_opt --import-path . %f -o %output
// EXEC: %run %run_opt %output %run_args | compare %n.splice.old.cj
// EXEC: %cpfile %n.splice.new.cj %n.macro.cj
// EXEC: %compiler %incrementalCompile %cmp_opt %n.macro.cj --compile-macro --output-dir .
// EXEC: %compiler %cmp_opt --import-path . %f -o %output
// EXEC: %run %run_opt %output %run_args | compare %n.splice.new.cj
// EXEC: %compiler %incrementalCompile %cmp_opt %n.macro.cj --compile-macro --output-dir .
// EXEC: cat .cached/*.log | compare NoChange.expect

package app
import mac.*
main() { println(@Val(0)) }
