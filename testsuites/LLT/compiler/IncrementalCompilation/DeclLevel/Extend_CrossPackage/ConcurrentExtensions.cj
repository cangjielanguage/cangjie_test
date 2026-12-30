// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: %n.old.cj %n.new.cj %n.invalid.cj %n.appOld.cj %n.appNew.cj
// EXEC: %mkdir dep app out optimized debug
// EXEC: %cpfile %f app/main.cj
// EXEC: %cpfile %n.old.cj dep/dep.cj
// EXEC: %cpfile %n.appOld.cj app/ext.cj
// EXEC: %compiler -O2 -p dep --output-type=staticlib -o libdep.%lib_extension --output-dir out
// EXEC: %compiler -O2 -p app %incrementalCompile --import-path out -L out -l dep --output-dir optimized -o %output
// EXEC: %cpfile %n.new.cj dep/dep.cj
// EXEC: %cpfile %n.appNew.cj app/ext.cj
// EXEC: %compiler -O2 -p dep --output-type=staticlib -o libdep.%lib_extension --output-dir out
// EXEC: %compiler -O2 -p app %incrementalCompile --import-path out -L out -l dep --output-dir optimized -o %output
// EXEC: %run %run_opt optimized/%output %run_args
// EXEC: %cpfile %n.old.cj dep/dep.cj
// EXEC: %cpfile %n.appOld.cj app/ext.cj
// EXEC: %compiler -O0 -p dep --output-type=staticlib -o libdep.%lib_extension --output-dir out
// EXEC: %compiler -O0 -p app %incrementalCompile --import-path out -L out -l dep --output-dir debug -o %output
// EXEC: %cpfile %n.invalid.cj dep/dep.cj
// EXEC: %cpfile %n.appNew.cj app/ext.cj
// EXEC: %compiler -O0 -p dep --output-type=staticlib -o libdep.%lib_extension --output-dir out
// EXEC-PIPE-1: %compiler -O0 -p app %incrementalCompile --import-path out -L out -l dep --output-dir debug -o %output 2>&1 | compare %f

package app
import dep.S

func callDep(s: S): Int64 { s.fromDep() }
func callApp(s: S): Int64 { s.fromApp() }

main(): Int64 {
    let s = S()
    if (callDep(s) == 999 && callApp(s) == 333) { 0 } else { 1 }
}

// ASSERT: scan mismatched types
