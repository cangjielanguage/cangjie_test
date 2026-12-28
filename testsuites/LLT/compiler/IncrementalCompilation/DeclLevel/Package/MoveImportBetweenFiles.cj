// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: %n.aOld.cj %n.aNew.cj %n.bOld.cj %n.bNew.cj
// EXEC: %mkdir dep app out
// EXEC: %cpfile %f dep/dep.cj
// EXEC: %compiler -p dep --output-type=staticlib -o libdep.%lib_extension --output-dir out
// EXEC: %cpfile %n.aOld.cj app/a.cj
// EXEC: %cpfile %n.bOld.cj app/b.cj
// EXEC: %compiler %incrementalCompile -p app --import-path out -L out -l dep -o %output
// EXEC: %cpfile %n.aNew.cj app/a.cj
// EXEC: %cpfile %n.bNew.cj app/b.cj
// EXEC-PIPE-1: %compiler %incrementalCompile -p app --import-path out -L out -l dep -o %output 2>&1 | compare %f

package dep

public func helper(): Int64 { 7 }

// ASSERT: scan undeclared identifier 'helper'
