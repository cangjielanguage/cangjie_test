// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: check_foreign_annotations.py
// EXEC: %compiler %cmp_opt -O0 %f -o %output
// EXEC: %run %output
// EXEC: %compiler %cmp_opt -O2 -g %f -o %output
// EXEC: %run %output
// EXEC: %compiler %cmp_opt --disable-reflection %f -o %output
// EXEC: %run %output
// (DEBUG_OPTION) EXEC: %compiler %cmp_opt -O0 --dump-chir --dump-ir %f -o %output
// (DEBUG_OPTION) EXEC: %python check_foreign_annotations.py %n
// EXEC: %compiler %cmp_opt -j1 --experimental --incremental-compile %f -o %output
// EXEC: %run %output
// EXEC: %compiler %cmp_opt -j1 --experimental --incremental-compile %f -o %output
// EXEC: %run %output

const func tagValue(): Int64 { 42 }

@Annotation[target: [GlobalFunction]]
public class FunctionTag {
    let value: Int64
    public const init(value: Int64) { this.value = value }
}

@Annotation[target: [Parameter]]
public class ParameterTag { public const init() {} }

@FunctionTag[tagValue()]
foreign func f(@ParameterTag x: Int32): Int32

// These names collide if an assumed three-character mangle prefix is removed.
@FunctionTag[1]
foreign func abc_tail(@ParameterTag x: Int32): Int32
@FunctionTag[2]
foreign func xyz_tail(@ParameterTag x: Int32): Int32

@FunctionTag[3]
foreign func abs(@ParameterTag x: Int32): Int32

main(): Int64 {
    let result = unsafe { abs(-7) }
    if (result != 7) { return 1 }
    return 0
}
