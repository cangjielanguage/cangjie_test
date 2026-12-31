// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Issue #2170: imported annotation definitions and foreign declarations remain usable.
// SEPARATE-FILE: dep/definitions.cj
// EXEC: %compiler %cmp_opt -p dep --output-type=staticlib --output-dir dep -o libforeign_annos.a
package foreign_annos

@Annotation[target: [GlobalFunction]]
public class FunctionTag { public const init() {} }
@Annotation[target: [Parameter]]
public class ParameterTag { public const init() {} }
@Annotation[target: [Type]]
public class TypeOnly { public const init() {} }

@FunctionTag
foreign func abs(@ParameterTag x: Int32): Int32

@Frozen
public func callAbs(x: Int32): Int32 { unsafe { abs(x) } }

// SEPARATE-FILE: valid/main.cj
// EXEC: %compiler %cmp_opt -p valid --import-path dep dep/libforeign_annos.a -o app
// EXEC: %run ./app
// EXEC: %compiler %cmp_opt -O2 -p valid --import-path dep dep/libforeign_annos.a -o app
// EXEC: %run ./app
// EXEC: %compiler %cmp_opt -j1 --experimental --incremental-compile -p valid --import-path dep dep/libforeign_annos.a -o app
// EXEC: %run ./app
package foreign_anno_consumer
import foreign_annos.*

@FunctionTag
foreign func f(@ParameterTag x: Int32): Int32

main(): Int64 {
    if (callAbs(-11) != 11) { return 1 }
    return 0
}

// SEPARATE-FILE: invalid/main.cj
// EXEC-PIPE-1: %compiler %cmp_opt -p invalid --import-path dep --output-type=staticlib 2>&1 | compare %f
// EXEC-PIPE-1: %compiler %cmp_opt -O2 --disable-reflection -p invalid --import-path dep --output-type=staticlib 2>&1 | compare %f
package foreign_anno_invalid
import foreign_annos.*

@TypeOnly
foreign func f(@TypeOnly x: Int32): Int32

// ASSERT: scan error: '@TypeOnly' not applicable to global function
// ASSERT: scan error: '@TypeOnly' not applicable to parameter
// ASSERT: scan 2 errors generated
