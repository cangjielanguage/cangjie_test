// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: %n.old.cj %n.new.cj
// EXEC: %mkdir dep out cache
// EXEC: %move %n.old.cj dep/dep.cj
// EXEC: %compiler -p dep --output-type=staticlib -o libdep.%lib_extension --output-dir out
// EXEC: %compiler %f %incrementalCompile --import-path out -L out -l dep --output-dir cache -o %output
// EXEC: %run %run_opt cache/%output %run_args | compare %f
// EXEC: %rmfile dep/dep.cj
// EXEC: %move %n.new.cj dep/dep.cj
// EXEC: %compiler -p dep --output-type=staticlib -o libdep.%lib_extension --output-dir out
// EXEC: %compiler %f %incrementalCompile --import-path out -L out -l dep --output-dir cache -o %output
// EXEC: %run %run_opt cache/%output %run_args | compare %f

package app
import dep.*

func readPayload(e: E): Int64 {
    match (e) {
        case A(_, y) => y
        case _ => 0
    }
}

main() {
    println(readPayload(makeE()))
}

// ASSERT: scan 777
