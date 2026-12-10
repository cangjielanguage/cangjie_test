// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %local %cmp_opt %f -Woff all -o %output
// RUN-EXEC: %run %run_opt %output %run_args
// EXEC: %compiler %local %cmp_opt %enableO2 %f -Woff all -o %output
// RUN-EXEC: %run %run_opt %output %run_args

interface I { func get(this @local?): Int64 }
struct S <: Copyable & I {
    let value: Int64
    init(value: Int64) { this.value = value }
    public func get(this @local?): Int64 { value }
}
class Box {
    let value: Int64
    exclave init(this @local!, value: Int64) { this.value = value }
    public func read(this @local?): Int64 { value }
}
class LocalResult <: I {
    let value: Int64
    exclave init(this @local!, value: Int64) { this.value = value }
    public func get(this @local?): Int64 { value }
}
var trace: Int64 = 0
var evaluations: Int64 = 0
class R <: Resource {
    public func isClosed(): Bool { false }
    public func close(): Unit { trace = trace * 10 + 2 }
}
func mark(value: Int64): S {
    evaluations++
    trace = trace * 10 + 1
    S(value)
}
func throwsValue(): S {
    evaluations++
    trace = trace * 10 + 1
    throw Exception("value")
}
func clobber(): I @local! { S(-1) }
func read(value: ?I @local?): Int64 {
    match (value) {
        case Some(item) => item.get()
        case None => -1
    }
}
func readNested(value: ??I @local?): Int64 {
    match (value) {
        case Some(item) => read(item)
        case None => -1
    }
}
func inTry(): I @local! {
    try { return mark(7) } catch (_: Exception) { return S(-1) }
}
func inCatch(): I @local! {
    try { throw Exception("catch") } catch (_: Exception) { return mark(7) }
}
func optional(): ?I @local! {
    try { return mark(7) } catch (_: Exception) { return S(-1) }
}
func nestedOption(): ??I @local? {
    try { return mark(7) } catch (_: Exception) { return S(-1) }
}
func generic<T>(value: T @local!): ?I @local! where T <: Copyable & I {
    try { return value } catch (_: Exception) { return value }
}
func localData(): I @local! {
    let box: Box @local! = Box(7)
    try { return mark(box.value) } catch (_: Exception) { return S(-1) }
}
func conditional(first: Bool): I @local! {
    try {
        if (first) { return mark(7) } else { return mark(8) }
    } catch (_: Exception) { return S(-1) }
}
func matched(value: Int64): I @local! {
    try {
        match (value) {
            case 0 => return mark(7)
            case _ => return mark(8)
        }
    } catch (_: Exception) { return S(-1) }
}
func compound(first: Bool): I @local! {
    try { return if (first) { mark(7) } else { mark(8) } }
    catch (_: Exception) { return S(-1) }
}
func alias(): I @local! {
    let value: S @local! = S(7)
    try {
        let copied = value
        return copied
    } catch (_: Exception) { return S(-1) }
}
func parenthesized(): I @local! {
    try { (return mark(7)) } catch (_: Exception) { return S(-1) }
}
func forLoop(): I @local! {
    try {
        for (i in 0..3) {
            if (i == 1) { return mark(7) }
        }
    } catch (_: Exception) { return S(-1) }
    return S(-2)
}
func whileLoop(): I @local! {
    var i = 0
    try {
        while (i < 3) {
            i++
            if (i == 2) { return mark(7) }
        }
    } catch (_: Exception) { return S(-1) }
    return S(-2)
}
func expressionThrows(): I @local! {
    try { return throwsValue() } catch (_: Exception) {
        trace = trace * 10 + 2
        return S(7)
    }
}
func finallyNormal(): I @local! {
    try { return mark(7) } finally { trace = trace * 10 + 2 }
}
func catchFinally(): I @local! {
    try { throw Exception("catch finally") } catch (_: Exception) {
        return mark(7)
    } finally { trace = trace * 10 + 2 }
}
func finallyOverride(): I @local! {
    try { return mark(7) } finally {
        trace = trace * 10 + 2
        return S(9)
    }
}
func finallyThrows(): I @local! {
    try { return mark(7) } finally {
        trace = trace * 10 + 2
        throw Exception("finally")
    }
}
func nestedFinally(): I @local! {
    try {
        try { return mark(7) } finally { trace = trace * 10 + 2 }
    } finally { trace = trace * 10 + 3 }
}
func throwingExpressionFinally(): I @local! {
    try { return throwsValue() } finally { trace = trace * 10 + 2 }
}
func resourceReturn(): I @local! {
    try (resource = R()) { return mark(7) }
    return S(-1)
}
func optionalFinally(): ?I @local! {
    try { return mark(7) } finally { trace = trace * 10 + 2 }
}
func nestedOptionFinally(): ??I @local? {
    try { return mark(7) } finally { trace = trace * 10 + 2 }
}
func genericFinally<T>(value: T @local!): ?I @local! where T <: Copyable & I {
    try { return value } finally { trace = 2 }
}
func snapshotFinally(): I @local! {
    var value = S(7)
    try { return value } finally {
        value = S(9)
        trace = value.get()
    }
}
func localDataFinally(): I @local! {
    let box: Box @local! = Box(7)
    try { return mark(box.value) } finally { trace = trace * 10 + box.value - 5 }
}
func forFinally(): I @local! {
    for (i in 0..3) {
        try {
            if (i == 1) { return mark(7) }
        } finally { trace = trace * 10 + 2 }
    }
    return S(-1)
}
func nestedFinallyOverride(): I @local! {
    try {
        try { return mark(7) } finally {
            trace = trace * 10 + 2
            return S(9)
        }
    } finally { trace = trace * 10 + 3 }
}
func rethrowFinallyOverride(): I @local! {
    try { throw Exception("rethrow") } finally { return mark(7) }
}
func nestedRethrowFinallyOverride(): I @local! {
    try {
        try { throw Exception("nested rethrow") } finally { return mark(7) }
    } finally { trace = trace * 10 + 2 }
}
func cleanupInRethrowFinally(): I @local! {
    try { throw Exception("cleanup in rethrow") } finally {
        try { return mark(7) } finally { trace = trace * 10 + 2 }
    }
}
func sourceExclaveFinally(fail: Bool): I @local! {
    try {
        if (fail) { throw Exception("source exclave") }
    } finally { exclave { LocalResult(7) } }
    return S(-1)
}
func finallyRethrows(error: Exception): I @local! {
    try {
        try { return mark(7) } finally {
            trace = trace * 10 + 2
            try { throw error } catch (caught: Exception) { throw caught }
        }
    } finally { trace = trace * 10 + 3 }
}
func finallyReplacesException(error: Exception): I @local! {
    try { return throwsValue() } finally {
        trace = trace * 10 + 2
        throw error
    }
}
func propagateException(error: Exception): I @local! {
    try { throw error } finally { trace = 2 }
}
func outerFinallyOverridesThrow(): I @local! {
    try {
        try { return mark(7) } finally {
            trace = trace * 10 + 2
            throw Exception("inner finally")
        }
    } finally {
        trace = trace * 10 + 3
        return S(9)
    }
}
func coalesceReturn(option: ?Int64): I @local! {
    let box: Box @local! = Box(7)
    try {
        let value = option ?? return mark(box.read())
        return S(value)
    } catch (_: Exception) { return S(-1) }
}
func coalesceTail(option: ?Int64): I @local! {
    let box: Box @local! = Box(7)
    try {
        let value = option ?? return mark(box.read())
        S(value)
    } catch (_: Exception) { S(-1) }
}
func coalesceThrows(option: ?Int64): I @local! {
    try {
        let value = option ?? return throwsValue()
        return S(value)
    } catch (_: Exception) {
        trace = trace * 10 + 2
        let box: Box @local! = Box(7)
        return S(box.read())
    }
}
func coalesceInCatch(option: ?Int64): I @local! {
    try { throw Exception("coalesce in catch") } catch (_: Exception) {
        let value = option ?? return mark(7)
        return S(value)
    } finally { trace = trace * 10 + 2 }
}
func tailLocal(): ?Int64 @local! {
    let box: Box @local! = Box(7)
    box.read()
}
func explicitLocal(): ?Int64 @local! {
    let box: Box @local! = Box(7)
    return box.read()
}
func tailIfLocal(first: Bool): ?Int64 @local! {
    let box: Box @local! = Box(7)
    if (first) { box.read() } else { box.read() + 1 }
}
func tailMatchLocal(first: Bool): ?Int64 @local! {
    let box: Box @local! = Box(7)
    match (first) {
        case true => box.read()
        case false => box.read() + 1
    }
}
func tailTryLocal(fail: Bool): ?Int64 @local! {
    let box: Box @local! = Box(7)
    try {
        if (fail) { throw Exception("tail try") }
        box.read()
    } catch (_: Exception) { box.read() + 1 }
}
func nestedFunction(): Int64 {
    try {
        let f: () -> I @local! = { => S(7) }
        return f().get()
    } catch (_: Exception) { return -1 }
}
exclave func existingExclave(): I @local! {
    try { return mark(7) } finally { trace = trace * 10 + 2 }
}
func heapControl(): I {
    try { return mark(7) } finally { trace = trace * 10 + 2 }
}
func externalControl(value: I @local!): I @local! {
    trace = 1
    try { return value } finally { trace = trace * 10 + 2 }
}
func check(value: Int64, expected: Int64, expectedTrace: Int64, expectedEvaluations: Int64): Bool {
    let passed = value == expected && trace == expectedTrace && evaluations == expectedEvaluations
    if (!passed) {
        println("value=${value} trace=${trace} evaluations=${evaluations}")
    }
    trace = 0
    evaluations = 0
    passed
}
func checkValue(value: I @local?, expected: Int64, expectedTrace: Int64, expectedEvaluations: Int64): Bool {
    for (_ in 0..32) { clobber() }
    check(value.get(), expected, expectedTrace, expectedEvaluations)
}
func checkOptional(value: ?I @local?, expectedTrace: Int64, expectedEvaluations: Int64): Bool {
    for (_ in 0..32) { clobber() }
    check(read(value), 7, expectedTrace, expectedEvaluations)
}
func checkNested(value: ??I @local?, expectedTrace: Int64, expectedEvaluations: Int64): Bool {
    for (_ in 0..32) { clobber() }
    check(readNested(value), 7, expectedTrace, expectedEvaluations)
}
main(): Int64 {
    if (!checkValue(inTry(), 7, 1, 1)) { return 1 }
    if (!checkValue(inCatch(), 7, 1, 1)) { return 2 }
    if (!checkOptional(optional(), 1, 1)) { return 3 }
    if (!checkNested(nestedOption(), 1, 1)) { return 4 }
    let value: S @local! = S(7)
    if (!checkOptional(generic(value), 0, 0)) { return 5 }
    if (!checkValue(localData(), 7, 1, 1)) { return 6 }
    if (!checkValue(conditional(true), 7, 1, 1)) { return 7 }
    if (!checkValue(conditional(false), 8, 1, 1)) { return 8 }
    if (!checkValue(matched(0), 7, 1, 1)) { return 9 }
    if (!checkValue(matched(1), 8, 1, 1)) { return 10 }
    if (!checkValue(compound(true), 7, 1, 1)) { return 11 }
    if (!checkValue(compound(false), 8, 1, 1)) { return 12 }
    if (!checkValue(alias(), 7, 0, 0)) { return 13 }
    if (!checkValue(parenthesized(), 7, 1, 1)) { return 14 }
    if (!checkValue(forLoop(), 7, 1, 1)) { return 15 }
    if (!checkValue(whileLoop(), 7, 1, 1)) { return 16 }
    if (!checkValue(expressionThrows(), 7, 12, 1)) { return 17 }
    if (!checkValue(finallyNormal(), 7, 12, 1)) { return 18 }
    if (!checkValue(catchFinally(), 7, 12, 1)) { return 19 }
    if (!checkValue(finallyOverride(), 9, 12, 1)) { return 20 }
    try {
        finallyThrows()
        return 21
    } catch (error: Exception) {
        if (error.message != "finally" || !check(0, 0, 12, 1)) { return 21 }
    }
    if (!checkValue(nestedFinally(), 7, 123, 1)) { return 22 }
    try {
        throwingExpressionFinally()
        return 23
    } catch (error: Exception) {
        if (error.message != "value" || !check(0, 0, 12, 1)) { return 23 }
    }
    if (!checkValue(resourceReturn(), 7, 12, 1)) { return 24 }
    if (!checkOptional(optionalFinally(), 12, 1)) { return 25 }
    if (!checkNested(nestedOptionFinally(), 12, 1)) { return 26 }
    if (!checkOptional(genericFinally(value), 2, 0)) { return 27 }
    if (!checkValue(snapshotFinally(), 7, 9, 0)) { return 28 }
    if (!checkValue(localDataFinally(), 7, 12, 1)) { return 29 }
    if (!checkValue(forFinally(), 7, 212, 1)) { return 30 }
    if (!checkValue(nestedFinallyOverride(), 9, 123, 1)) { return 31 }
    try { rethrowFinallyOverride(); return 32 } catch (error: Exception) {
        if (error.message != "rethrow" || !check(0, 0, 1, 1)) { return 32 }
    }
    try { nestedRethrowFinallyOverride(); return 33 } catch (error: Exception) {
        if (error.message != "nested rethrow" || !check(0, 0, 12, 1)) { return 33 }
    }
    try { cleanupInRethrowFinally(); return 34 } catch (error: Exception) {
        if (error.message != "cleanup in rethrow" || !check(0, 0, 12, 1)) { return 34 }
    }
    if (!checkValue(sourceExclaveFinally(false), 7, 0, 0)) { return 35 }
    if (!checkValue(sourceExclaveFinally(true), 7, 0, 0)) { return 36 }
    if (!check(nestedFunction(), 7, 0, 0)) { return 37 }
    if (!checkValue(existingExclave(), 7, 12, 1)) { return 38 }
    if (!checkValue(heapControl(), 7, 12, 1)) { return 39 }
    let external: I @local! = S(7)
    if (!checkValue(externalControl(external), 7, 12, 0)) { return 40 }
    let original = Exception("original")
    try {
        finallyRethrows(original)
        return 41
    } catch (error: Exception) {
        if (!refEq(error, original) || !check(0, 0, 123, 1)) { return 41 }
    }
    let replacement = Exception("replacement")
    try {
        finallyReplacesException(replacement)
        return 42
    } catch (error: Exception) {
        if (!refEq(error, replacement) || !check(0, 0, 12, 1)) { return 42 }
    }
    try {
        propagateException(original)
        return 43
    } catch (error: Exception) {
        if (!refEq(error, original) || !check(0, 0, 2, 0)) { return 43 }
    }
    try { outerFinallyOverridesThrow(); return 44 } catch (error: Exception) {
        if (error.message != "inner finally" || !check(0, 0, 123, 1)) { return 44 }
    }
    if (!checkValue(coalesceReturn(None), 7, 1, 1)) { return 45 }
    if (!checkValue(coalesceReturn(Some(8)), 8, 0, 0)) { return 46 }
    if (!checkValue(coalesceThrows(None), 7, 12, 1)) { return 47 }
    if (!checkValue(coalesceThrows(Some(8)), 8, 0, 0)) { return 48 }
    if (!checkValue(coalesceInCatch(None), 7, 12, 1)) { return 49 }
    if (!checkValue(coalesceInCatch(Some(8)), 8, 2, 0)) { return 50 }
    let results = [tailLocal(), explicitLocal(), tailIfLocal(true), tailIfLocal(false),
        tailMatchLocal(true), tailMatchLocal(false), tailTryLocal(false), tailTryLocal(true)]
    for (_ in 0..32) { clobber() }
    for (i in 0..results.size) {
        let expected = if (i == 3 || i == 5 || i == 7) { 8 } else { 7 }
        if ((results[i] ?? -1) != expected) { return 51 }
    }
    if (!checkValue(coalesceTail(None), 7, 1, 1)) { return 52 }
    if (!checkValue(coalesceTail(Some(8)), 8, 0, 0)) { return 53 }
    0
}
