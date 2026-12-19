// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// DEPENDENCE: enum_ctor_annotations.def.cj
// EXEC: %compiler %cmp_opt %n.cj enum_ctor_annotations.def.cj -o %output
// EXEC-PIPE-0: %run %output
// EXEC: %mkdir common
// EXEC: %compiler %cmp_opt --experimental --output-type=chir enum_ctor_annotations.def.cj --output-dir common -o ctorannos.chir
// EXEC: %compiler %cmp_opt --experimental %n.cj --common-part-cjo=common/ctorannos.cjo --common-part-chir=common/ctorannos.chir -o %output
// EXEC-PIPE-0: %run %output

// EXEC: %compiler %cmp_opt -O2 --experimental --output-type=chir enum_ctor_annotations.def.cj --output-dir common -o ctorannos.chir
// EXEC: %compiler %cmp_opt -O2 --experimental %n.cj --common-part-cjo=common/ctorannos.cjo --common-part-chir=common/ctorannos.chir -o %output
// EXEC-PIPE-0: %run %output

package ctorannos
import std.reflect.*
main(): Int64 {
    let ti = (TypeInfo.of(E.A) as EnumTypeInfo).getOrThrow()
    if (ti.constructors.size != 3) { return 4 }
    var seenA = false
    var seenB = false
    var seenC = false
    for (ctor in ti.constructors) {
        if (ctor.name == "A") { seenA = true }
        else if (ctor.name == "B") { seenB = true }
        else if (ctor.name == "C") { seenC = true }
        else { return 5 }
        if (ctor.name == "C") {
            if (ctor.annotations.size != 0) { return 1 }
        } else {
            if (ctor.annotations.size != 1) { return 2 }
            for (annotation in ctor.annotations) {
                if (!(annotation is Tag)) { return 3 }
            }
        }
    }
    return if (seenA && seenB && seenC) { 0 } else { 6 }
}
