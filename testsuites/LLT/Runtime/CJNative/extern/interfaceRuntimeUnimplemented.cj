// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC-PIPE-1: %compiler %cmp_opt %f -o %output 2>&1 | compare %f
// ASSERT: scan-1 error: can not instantiate 'Generics-T' by interface or abstract class 'Interface-AbstractRT' for it has unimplemented static member
// ASSERT: scan-1 interfaceRuntimeUnimplemented.cj:18:40:
// ASSERT: scan-1 1 error generated

// Negative: an interface cannot be used as the type argument of `ForeignRuntime<T>`
// while leaving its static functions abstract. The generic type completeness check
// rejects the declaration at `AbstractRT` before the `Extern<T>` operations below
// are desugared. This case now guards that declaration-time diagnostic. The explicit
// `fromExtern` form is checked in `interfaceRuntimeUnimplementedFromExtern.cj`.

interface AbstractRT <: ForeignRuntime<AbstractRT> {}

func memberRead(e: Extern<AbstractRT>): Extern<AbstractRT> { return e.field }

func memberWrite(e: Extern<AbstractRT>): Unit {
    e.field = 1
    ()
}

func indexRead(e: Extern<AbstractRT>): Extern<AbstractRT> { return e[0] }

func indexWrite(e: Extern<AbstractRT>): Unit {
    e[0] = 1
    ()
}

func call(e: Extern<AbstractRT>): Extern<AbstractRT> { return e(1) }

func coerce(): Extern<AbstractRT> { return 1 }

main() {}
