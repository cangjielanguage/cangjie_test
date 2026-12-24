// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC: %mkdir tmps
// EXEC: %compiler %local %cmp_opt -O0 %disableAPC %save_temps_opt=tmps %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args
// EXEC: %llvmDissembler tmps/%n.bc -o tmps/%n.ll
// EXEC-PIPE: %cat tmps/%n.ll 2>&1 | compare %f
// ASSERT: regex define [^\n]*GenPairIG_E4passHWLEv\$withoutTI[^\n]*\{\n[^}]*llvm\.cj\.gcwrite\.generic\.payload\(
// ASSERT: regex-not define [^\n]*GenPairIG_E4passHWLEv\$withoutTI[^\n]*\{\n[^}]*llvm\.memcpy

class Ref {
    public var v: Int64
    public init(v: Int64) { this.v = v }
}

struct GenPair<T> {
    public demode var r: Ref
    public demode var t: T
    public exclave init(this @ local!, r: Ref, t: T) {
        this.r = r
        this.t = t
    }
    public exclave func pass(this @ local!): Unit { sink<GenPair<T>>(this) }
}

@Attribute[NoInline]
func sink<U>(x: U @ local?): Unit { let _ = x }

main(): Int64 {
    let g: GenPair<Int64> @ local! = GenPair<Int64>(Ref(42), 7) @ local!
    g.pass()
    return 0
}
