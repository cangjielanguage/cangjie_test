// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %local %f -o %output
// RUN-EXEC-PIPE: %run %run_opt %output %run_args | compare %f

interface I { func get(this @local?): Int64 }
struct S <: Copyable & I {
    let value: Int64
    init(x: Int64) { value = x }
    exclave init(this @local!, x: Int64) { value = x }
    public func get(this @local?): Int64 { value }
}
struct G<T> <: I {
    let value: T
    let tag: Int64
    init(x: T, tag: Int64) {
        value = x
        this.tag = tag
    }
    exclave init(this @local!, x: T @local!, tag: Int64) {
        value = x
        this.tag = tag
    }
    public func get(this @local?): Int64 { tag }
}
extend<T> G<T> <: Copyable where T <: Copyable {}

func heapStruct(): I @local? {
    let value: G<String> = G<String>("abc", 3)
    value
}
func regionStruct(): Int64 {
    let n = G<String>("abcd", 4) @local!
    let view: I @local? = n
    view.get()
}
func copyableExtension(): I @local? {
    let value = G<Int64>(0, 9) @local!
    value
}
func copyOption(x: Int64): ?I @local? {
    let value = S(x) @local!
    value
}
func copyOptionalHeap(x: Int64): ?I @local? {
    S(x)
}
func copyLocalStruct(x: Int64): I @local? {
    let value = S(x) @local!
    value
}
func genericWithoutCopy<T>(value: T): I @local? where T <: I {
    value
}
func readOptional(value: ?I @local?): Int64 {
    match (value) {
        case Some(i) => i.get()
        case None => -1
    }
}
main(): Int64 {
    let c = genericWithoutCopy(G<String>("xy", 2))
    let d = heapStruct()
    let e = copyOption(5)
    let f = copyOptionalHeap(6)
    println("${c.get()} ${d.get()}")
    let direct = copyLocalStruct(8)
    let extended = copyableExtension()
    println("${regionStruct()} ${readOptional(e)} ${readOptional(f)} ${direct.get()} ${extended.get()}")
    0
}

// ASSERT: scan 2 3
// ASSERT: scan 4 5 6 8 9
