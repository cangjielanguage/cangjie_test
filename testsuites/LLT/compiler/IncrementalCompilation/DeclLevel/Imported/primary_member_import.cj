// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: %n.old.cj %n.new.cj %n.outer.cj ../Cache/Incr.expect ../Cache/NoChange.expect
// EXEC: %mkdir %n.libout
// EXEC: %cpfile %n.old.cj %n.lib.cj
// EXEC: %compiler %incrementalCompile %cmp_opt --output-type=staticlib %n.lib.cj %n.outer.cj --output-dir %n.libout -o liblayout.%lib_extension
// EXEC: %compiler %incrementalCompile %cmp_opt --import-path %n.libout -L %n.libout -llayout %f -o %output
// EXEC: %run %run_opt %output %run_args | compare %f
// EXEC: %cpfile %n.new.cj %n.lib.cj
// EXEC: %compiler %incrementalCompile %cmp_opt --output-type=staticlib %n.lib.cj %n.outer.cj --output-dir %n.libout -o liblayout.%lib_extension
// EXEC: %compiler %incrementalCompile %cmp_opt --import-path %n.libout -L %n.libout -llayout %f -o %output
// EXEC: cat .cached/*.log | compare Incr.expect
// EXEC: %run %run_opt %output %run_args | compare %f
// EXEC: %cpfile %n.old.cj %n.lib.cj
// EXEC: %compiler %incrementalCompile %cmp_opt --output-type=staticlib %n.lib.cj %n.outer.cj --output-dir %n.libout -o liblayout.%lib_extension
// EXEC: %compiler %incrementalCompile %cmp_opt --import-path %n.libout -L %n.libout -llayout %f -o %output
// EXEC: %run %run_opt %output %run_args | compare %f
// EXEC: %compiler %incrementalCompile %cmp_opt --import-path %n.libout -L %n.libout -llayout %f -o %output
// EXEC: cat .cached/*.log | compare NoChange.expect

import layout.*
main() {
    let h = Holder()
    println("${h.o.tail},${h.after}")
}

// ASSERT: scan 99,777
