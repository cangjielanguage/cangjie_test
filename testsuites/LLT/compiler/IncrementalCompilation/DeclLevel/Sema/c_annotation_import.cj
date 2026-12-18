// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: %n.old.cj %n.new.cj
// EXEC: %mkdir %n.libout
// EXEC: %cpfile %n.old.cj %n.lib.cj
// EXEC: %compiler %incrementalCompile %cmp_opt --output-type=staticlib %n.lib.cj --output-dir %n.libout -o libannotationlib.%lib_extension
// EXEC: %compiler %incrementalCompile %cmp_opt --import-path %n.libout -L %n.libout -lannotationlib %f -o %output
// EXEC: %cpfile %n.new.cj %n.lib.cj
// EXEC: %compiler %incrementalCompile %cmp_opt --output-type=staticlib %n.lib.cj --output-dir %n.libout -o libannotationlib.%lib_extension
// EXEC-PIPE-1: %compiler %incrementalCompile %cmp_opt --diagnostic-format=noColor --import-path %n.libout -L %n.libout -lannotationlib %f -o %output 2>&1 | compare %f

import annotationlib.*
main() { println(f()) }

// ASSERT: scan unsafe function or native function should be invoked in unsafe context
