// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %local %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args

interface I { func get(this @local?): Int64 }
struct S <: Copyable & I {
    let value: Int64
    init(value: Int64) { this.value = value }
    public func get(this @local?): Int64 { value }
}
let original = Exception("x")
let replacement = Exception("replacement")
var trace = 0
var evaluations = 0

func makeCopy(): S { evaluations++; S(21) }
func makeInt(): Int64 { evaluations++; 21 }
func throwingValue(): S { evaluations++; throw replacement }
func plainInt(): Int64 {
    try { throw original } finally { trace++; return makeInt() }
}
func heapI(): I {
    try { throw original } finally { trace++; return makeCopy() }
}
func localI(): I @local! {
    try { throw original } finally { trace++; return makeCopy() }
}
func localOpt(): ?Int64 @local! {
    try { throw original } finally { trace++; return makeInt() }
}
func optional(): ?I @local? {
    try { throw original } finally { trace++; return makeCopy() }
}
func nestedOption(): ??I @local! {
    try { throw original } finally { trace++; return makeCopy() }
}
func generic<T>(value: T): I @local! where T <: Copyable & I {
    try { throw original } finally { trace++; return value }
}
func nested(): I @local! {
    try {
        try { throw original } finally { trace++; return makeCopy() }
    } finally { trace++ }
}
func cleanupInFinally(): I @local! {
    try { throw original } finally {
        try { return makeCopy() } finally { trace++ }
    }
}
func returnValueThrows(): I @local! {
    try { throw original } finally { trace++; return throwingValue() }
}
func finallyBreak(): I @local! {
    for (_ in 0..1) {
        try { throw original } finally { trace++; break }
    }
    return S(-1)
}
func finallyContinue(): I @local! {
    for (_ in 0..1) {
        try { throw original } finally { trace++; continue }
    }
    return S(-1)
}
func parenthesizedValue(): I @local! {
    try { throw original } finally { trace++; return (makeCopy()) }
}
func parenthesizedReturn(): I @local! {
    try { throw original } finally { trace++; (return makeCopy()) }
}
func nestedParentheses(): ?I @local? {
    try { throw original } finally { trace++; (((return ((makeCopy()))))) }
}
func parenthesizedInt(): Int64 {
    try { throw original } finally { trace++; ((return ((makeInt())))) }
}
func parenthesizedGeneric<T>(value: T): ?I @local! where T <: Copyable & I {
    try { throw original } finally { trace++; ((return ((value)))) }
}
func parenthesizedCoalesce(option: ?Int64): I @local! {
    try { throw original } finally {
        trace++
        let value = option ?? ((return ((makeCopy()))))
    }
}
func parenthesizedCleanup(): I @local! {
    try { throw original } finally {
        try { ((return ((makeCopy())))) } finally { trace++ }
    }
}
func parenthesizedThrow(): I @local! {
    try { throw original } finally { trace++; ((return ((throwingValue())))) }
}
func parenthesizedNormal(): I @local! {
    try { return makeCopy() } finally { trace++; ((return ((S(22))))) }
}
func check(error: Exception, expected: Exception, expectedTrace: Int64, expectedEvaluations: Int64): Bool {
    let passed = refEq(error, expected) && trace == expectedTrace && evaluations == expectedEvaluations
    trace = 0
    evaluations = 0
    passed
}
main(): Int64 {
    try { plainInt(); return 1 } catch (error: Exception) {
        if (!check(error, original, 1, 1)) { return 1 }
    }
    try { heapI(); return 2 } catch (error: Exception) {
        if (!check(error, original, 1, 1)) { return 2 }
    }
    try { localI(); return 3 } catch (error: Exception) {
        if (!check(error, original, 1, 1)) { return 3 }
    }
    try { localOpt(); return 4 } catch (error: Exception) {
        if (!check(error, original, 1, 1)) { return 4 }
    }
    try { optional(); return 5 } catch (error: Exception) {
        if (!check(error, original, 1, 1)) { return 5 }
    }
    try { nestedOption(); return 6 } catch (error: Exception) {
        if (!check(error, original, 1, 1)) { return 6 }
    }
    try { generic(S(21)); return 7 } catch (error: Exception) {
        if (!check(error, original, 1, 0)) { return 7 }
    }
    try { nested(); return 8 } catch (error: Exception) {
        if (!check(error, original, 2, 1)) { return 8 }
    }
    try { cleanupInFinally(); return 9 } catch (error: Exception) {
        if (!check(error, original, 1, 1)) { return 9 }
    }
    try { returnValueThrows(); return 10 } catch (error: Exception) {
        if (!check(error, replacement, 1, 1)) { return 10 }
    }
    try { finallyBreak(); return 11 } catch (error: Exception) {
        if (!check(error, original, 1, 0)) { return 11 }
    }
    try { finallyContinue(); return 12 } catch (error: Exception) {
        if (!check(error, original, 1, 0)) { return 12 }
    }
    try { parenthesizedValue(); return 13 } catch (error: Exception) {
        if (!check(error, original, 1, 1)) { return 13 }
    }
    try { parenthesizedReturn(); return 14 } catch (error: Exception) {
        if (!check(error, original, 1, 1)) { return 14 }
    }
    try { nestedParentheses(); return 15 } catch (error: Exception) {
        if (!check(error, original, 1, 1)) { return 15 }
    }
    try { parenthesizedInt(); return 16 } catch (error: Exception) {
        if (!check(error, original, 1, 1)) { return 16 }
    }
    try { parenthesizedGeneric(S(21)); return 17 } catch (error: Exception) {
        if (!check(error, original, 1, 0)) { return 17 }
    }
    try { parenthesizedCoalesce(None); return 18 } catch (error: Exception) {
        if (!check(error, original, 1, 1)) { return 18 }
    }
    try { parenthesizedCoalesce(Some(21)); return 19 } catch (error: Exception) {
        if (!check(error, original, 1, 0)) { return 19 }
    }
    try { parenthesizedCleanup(); return 20 } catch (error: Exception) {
        if (!check(error, original, 1, 1)) { return 20 }
    }
    try { parenthesizedThrow(); return 21 } catch (error: Exception) {
        if (!check(error, replacement, 1, 1)) { return 21 }
    }
    let result = parenthesizedNormal()
    if (result.get() != 22 || trace != 1 || evaluations != 1) { return 22 }
    0
}
