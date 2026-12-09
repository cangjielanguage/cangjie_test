/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC: %compiler %cmp_opt -O1 %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args
// EXEC: %compiler %cmp_opt -O2 %f -o %output
// RUN-EXEC: %run %run_opt %output %run_args

// An object allocated in a loop body and carried to the next iteration through
// a loop header phi (a local variable, a class field, an array element, a
// struct field, an `Option` payload, a closure capture, or one of two objects
// rotating with each other) stays alive across iterations. If partial escape
// analysis stack allocates it to a single alloca, every iteration reuses that
// slot, so the object of iteration N aliases the object of iteration N+1 and
// each iteration reads back the value it has just written. The miscompile is
// silent: the program runs and prints a wrong number.

// Compare against scalar references. Both fields of a pair represent the
// same previous value, so their sum must be twice the scalar result.

package v

class Node {
    var v: Int64
    init(v: Int64) { this.v = v }
}

class Holder {
    var p: Node
    init(p: Node) { this.p = p }
}

struct SH {
    var p: Node
    init(p: Node) { this.p = p }
}

func base(n: Int64): Int64 { var prev = Node(-1); var s = 0; for (i in 0..n) { let cur = Node(i); s += prev.v; prev = cur }; s }
func viaField(n: Int64): Int64 { let h = Holder(Node(-1)); var s = 0; for (i in 0..n) { let cur = Node(i); s += h.p.v; h.p = cur }; s }
func viaArray(n: Int64): Int64 { let a = [Node(-1)]; var s = 0; for (i in 0..n) { let cur = Node(i); s += a[0].v; a[0] = cur }; s }
func viaStruct(n: Int64): Int64 { var h = SH(Node(-1)); var s = 0; for (i in 0..n) { let cur = Node(i); s += h.p.v; h.p = cur }; s }
func viaOpt(n: Int64): Int64 { var prev: ?Node = None; var s = 0; for (i in 0..n) { let cur = Node(i); if (let Some(p) <- prev) { s += p.v }; prev = cur }; s }
func viaTwo(n: Int64): Int64 { var a = Node(-1); var b = Node(-2); var s = 0; for (i in 0..n) { let cur = Node(i); s += a.v * 10 + b.v; b = a; a = cur }; s }
func nested(n: Int64): Int64 { var prev = Node(-1); var s = 0; for (i in 0..n) { for (j in 0..2) { let cur = Node(i * 2 + j); s += prev.v; prev = cur } }; s }
func viaLambda(n: Int64): Int64 { var prev = Node(-1); var s = 0; for (i in 0..n) { let cur = Node(i); s += { => prev.v }(); prev = cur }; s }

struct Pair {
    var p: Node
    var i: Int64
    init(p: Node, i: Int64) { this.p = p; this.i = i }
}

class Box {
    var a: Pair
    init(a: Pair) { this.a = a }
}

func viaPair(n: Int64): Int64 {
    var prev = Pair(Node(-1), -1)
    var s = 0
    for (i in 0..n) {
        let cur = Pair(Node(i), i)
        s += prev.p.v + prev.i
        prev = cur
    }
    s
}

func viaTuple(n: Int64): Int64 {
    var prev = (Node(-1), -1)
    var s = 0
    for (i in 0..n) {
        let cur = (Node(i), i)
        s += prev[0].v + prev[1]
        prev = cur
    }
    s
}

func viaPairBox(n: Int64): Int64 {
    var prev = Pair(Node(-1), -1)
    var s = 0
    for (i in 0..n) {
        let cur = Box(Pair(Node(i), i))
        s += prev.p.v + prev.i
        prev = cur.a
    }
    s
}

func viaRef(n: Int64): Int64 {
    var prev = Node(-1)
    var s = 0
    for (i in 0..n) {
        let cur = Holder(Node(i))
        s += prev.v
        prev = cur.p
    }
    s
}

func viaArraySlot(n: Int64): Int64 {
    var prev = Node(-1)
    var s = 0
    for (i in 0..n) {
        let cur = Node(i)
        let slot = [prev, prev]
        slot[i % slot.size] = cur
        s += prev.v
        // Read the same slot using the opposite parity of the next index.
        prev = slot[1 - (i + 1) % slot.size]
    }
    s
}

func viaBranch(n: Int64): Int64 {
    var prev = Pair(Node(-1), -1)
    var s = 0
    for (i in 0..n) {
        let cur = Node(i)
        let pair = if (i % 2 == 0) { Pair(cur, i) } else { Pair(cur, cur.v) } // 2: alternate paths
        s += prev.p.v + prev.i
        prev = pair
    }
    s
}

func refBase(n: Int64): Int64 { var prev = -1; var s = 0; for (i in 0..n) { s += prev; prev = i }; s }
func refOpt(n: Int64): Int64 { var prev: ?Int64 = None; var s = 0; for (i in 0..n) { if (let Some(p) <- prev) { s += p }; prev = i }; s }
func refTwo(n: Int64): Int64 { var a = -1; var b = -2; var s = 0; for (i in 0..n) { s += a * 10 + b; b = a; a = i }; s }
func refNested(n: Int64): Int64 { var prev = -1; var s = 0; for (i in 0..n) { for (j in 0..2) { let cur = i * 2 + j; s += prev; prev = cur } }; s }
func refLambda(n: Int64): Int64 { var prev = -1; var s = 0; for (i in 0..n) { s += { => prev }(); prev = i }; s }

func check(name: String, actual: Int64, expected: Int64): Int64 {
    if (actual != expected) {
        println("FAIL ${name}: got ${actual}, expected ${expected}")
        return 1
    }
    return 0
}

main(): Int64 {
    var failed = 0
    for (n in [3, 5]) {
        let b = base(n)
        let f = viaField(n)
        let arr = viaArray(n)
        let st = viaStruct(n)
        let o = viaOpt(n)
        let tw = viaTwo(n)
        let ne = nested(n)
        let la = viaLambda(n)
        println("n=${n} base=${b} field=${f} array=${arr} struct=${st} opt=${o} two=${tw} nested=${ne} lambda=${la}")
        let expected = refBase(n)
        let pairSum = expected + expected
        failed += check("n=${n} base", b, expected)
        failed += check("n=${n} field", f, expected)
        failed += check("n=${n} array", arr, expected)
        failed += check("n=${n} struct", st, expected)
        failed += check("n=${n} pair", viaPair(n), pairSum)
        failed += check("n=${n} tuple", viaTuple(n), pairSum)
        failed += check("n=${n} pairBox", viaPairBox(n), pairSum)
        failed += check("n=${n} ref", viaRef(n), expected)
        failed += check("n=${n} arraySlot", viaArraySlot(n), expected)
        failed += check("n=${n} branch", viaBranch(n), pairSum)
        failed += check("n=${n} opt", o, refOpt(n))
        failed += check("n=${n} two", tw, refTwo(n))
        failed += check("n=${n} nested", ne, refNested(n))
        failed += check("n=${n} lambda", la, refLambda(n))
    }
    if (failed != 0) {
        println("failed ${failed} checks")
        return 1
    }
    println("all loop-carried shapes agree with the reference")
    return 0
}
