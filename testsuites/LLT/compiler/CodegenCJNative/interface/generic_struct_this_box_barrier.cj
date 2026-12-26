// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// EXEC: %mkdir tmps
// EXEC: %compiler %cmp_opt -O0 %disableAPC %save_temps_opt=tmps %f -o %output
// EXEC: %llvmDissembler tmps/%n.bc -o tmps/%n.ll
// EXEC-PIPE: %cat tmps/%n.ll | compare %f
// ASSERT: regex define [^\n]*GenPairIG_E7boxSelfHv\$withoutTI[^\n]*\{\n[^}]*call void @llvm\.cj\.gcwrite\.generic\.payload\(
// ASSERT: regex define [^\n]*GenPairIG_E7boxSelfHv\([^\n]*\{\n[^}]*call void @llvm\.cj\.gcread\.generic\(
// ASSERT: regex define [^\n]*GenPairIG_E4save[^\n(]*\$withoutTI[^\n]*\{\n[^}]*call void @llvm\.cj\.gcwrite\.generic\.payload\(
// ASSERT: regex define [^\n]*GenPairIG_E4save[^\n$(]*\([^\n]*\{\n[^}]*call void @llvm\.cj\.gcread\.generic\(
// ASSERT: regex define [^\n]*GenPairIG_E4pass[^\n(]*\$withoutTI[^\n]*\{\n[^}]*call void @llvm\.cj\.gcwrite\.generic\.payload\(
// ASSERT: regex-not define [^\n]*GenPairIG_E4pass[^\n(]*\$withoutTI[^\n]*\{\n[^}]*llvm\.memcpy
// RUN-EXEC: %run %run_opt %output %run_args

class Ref {
    public var v: Int64
    public init(v: Int64) { this.v = v }
}

interface IBoxed {
    func getTag(): Int64
}

struct GenPair<T> <: IBoxed {
    public var r: Ref
    public var t: T
    public init(r: Ref, t: T) {
        this.r = r
        this.t = t
    }
    public func getTag(): Int64 { this.r.v }
    public func save(dst: Holder<T>) { dst.item = this }
    public func pass(): Unit { sink<GenPair<T>>(this) }
    public func boxSelf(): IBoxed { this }
}

func sink<U>(x: U): Unit { let _ = x }

class Holder<T> {
    public var item: GenPair<T>
    public init(item: GenPair<T>) { this.item = item }
}

main(): Int64 {
    let pair = GenPair<Ref>(Ref(42), Ref(7))
    let dst = Holder<Ref>(GenPair<Ref>(Ref(0), Ref(0)))
    pair.save(dst)
    pair.pass()
    if (dst.item.r.v != 42 || dst.item.t.v != 7) {
        return 1
    }
    return pair.boxSelf().getTag() - 42
}
