// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: %n.old.cj %n.new.cj
// EXEC: %mkdir %n.libout
// EXEC: %cpfile %n.old.cj %n.lib.cj
// EXEC: %compiler %cmp_opt --output-type=staticlib %n.lib.cj -o liblib.%lib_extension --output-dir %n.libout
// EXEC: %compiler %incrementalCompile %cmp_opt --import-path %n.libout -L %n.libout -llib %f -o %output
// EXEC: %cpfile %n.new.cj %n.lib.cj
// EXEC: %compiler %cmp_opt --output-type=staticlib %n.lib.cj -o liblib.%lib_extension --output-dir %n.libout
// EXEC-PIPE-1: %compiler %incrementalCompile %cmp_opt --import-path %n.libout -L %n.libout -llib %f -o %output 2>&1 | compare %f

package app
import lib.*
func chk<T>(x: T): Int64 where T <: K { x.g() }
main() { println(chk(1)) }

// ASSERT: scan error: unable to infer generic argument of this function
