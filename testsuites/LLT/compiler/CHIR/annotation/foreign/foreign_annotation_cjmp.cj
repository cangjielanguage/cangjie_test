// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Issue #2170: retain serialized foreign annotations when merging the specific part.
// DEPENDENCE: check_foreign_annotations.py
// SEPARATE-FILE: common/annotations.cj
// EXEC: %compiler %cmp_opt --experimental --output-type=chir common/annotations.cj --output-dir common
package foreign_annotation_cjmp

@Annotation[target: [GlobalFunction]]
public class FunctionTag { public const init() {} }
@Annotation[target: [Parameter]]
public class ParameterTag { public const init() {} }

@FunctionTag
foreign func abs(@ParameterTag x: Int32): Int32
public func callAbs(x: Int32): Int32 { unsafe { abs(x) } }
public common func platformValue(): Int64

// SEPARATE-FILE: specific/main.cj
// EXEC: %compiler %cmp_opt --experimental specific/main.cj --common-part-chir=common/foreign_annotation_cjmp.chir --common-part-cjo=common/foreign_annotation_cjmp.cjo -o %output
// EXEC: %run %output
// (DEBUG_OPTION) EXEC: %compiler %cmp_opt --experimental specific/main.cj --common-part-chir=common/foreign_annotation_cjmp.chir --common-part-cjo=common/foreign_annotation_cjmp.cjo --dump-chir --dump-ir -o %output
// (DEBUG_OPTION) EXEC: %python check_foreign_annotations.py %n --only-abs
package foreign_annotation_cjmp

public specific func platformValue(): Int64 { 7 }
main(): Int64 {
    if (callAbs(-7) != 7 || platformValue() != 7) { return 1 }
    return 0
}
