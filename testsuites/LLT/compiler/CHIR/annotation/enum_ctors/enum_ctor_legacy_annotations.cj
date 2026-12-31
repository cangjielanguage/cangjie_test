// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: check_legacy_ctor_annotations.py
// SEPARATE-FILE: common/enum.cj
// EXEC: %compiler %cmp_opt --experimental --output-type=chir common/enum.cj --output-dir common -o enum_legacy.chir
// EXEC: %python check_legacy_ctor_annotations.py %chirDis common/enum_legacy.chir
package enumlegacy
public enum E { A | B(Int64) }

// SEPARATE-FILE: main.cj
// EXEC: %compiler %cmp_opt --experimental main.cj --common-part-cjo=common/enumlegacy.cjo --common-part-chir=legacy_enum.chir -o %output
// EXEC: %run %output
// EXEC: %compiler %cmp_opt --experimental main.cj --common-part-cjo=common/enumlegacy.cjo --common-part-chir=missing_name_enum.chir -o %output
// EXEC: %run %output
package enumlegacy
main(): Int64 {
    let a = E.A
    let b = E.B(2)
    let first = match (a) { case E.A => true; case _ => false }
    let second = match (b) { case E.B(value) => value == 2; case _ => false }
    return if (first && second) { 0 } else { 1 }
}
