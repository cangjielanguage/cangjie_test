// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// (CJNATIVE) EXEC: %compiler %cmp_opt %f --save-temps . -j1 --apc=1 --output-type=staticlib
// (CJNATIVE) EXEC: %llvmDissembler %n.bc -o %n.ll
// (CJNATIVE) EXEC: %cat %n.ll 2>&1 | compare %f
// (CJNATIVE) ASSERT: scan !"reflectVersion2", !"unknownSize"
// (CJNATIVE) ASSERT: scan-1 !"unknownSize"
// (CJNATIVE) ASSERT: scan !{!"enumKind2", !"reflectVersion1", !"reflectVersion2", !"none"}

// Generic enum: its layout size is unknown at compile time, so the reflection
// attrs must carry unknownSize (positive case). The runtime relies on this
// marker to pass the receiver as a full managed object; without it the generic
// enum receiver ABI regresses even though current runtime fallbacks may keep
// behavioral tests green.
enum GenE<T> {
    | A(T)
    | B
}

// Fixed-size enum: its attrs must NOT carry unknownSize (negative case,
// asserted by the exact attrs tuple above and by the single occurrence count).
enum PlainE {
    | C
    | D(Int64)
}

public func keep(): Int64 {
    let g = GenE<Int64>.A(1)
    let p = PlainE.D(2)
    let x = match (g) {
        case A(v) => v
        case B => 0
    }
    let y = match (p) {
        case C => 0
        case D(v) => v
    }
    x + y
}
