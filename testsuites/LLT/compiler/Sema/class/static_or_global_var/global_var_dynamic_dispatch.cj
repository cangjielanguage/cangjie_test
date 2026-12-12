// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %cmp_opt %n.cj -o %output 2>&1 |compare %f

// Calls dispatched dynamically are followed into the overriding or implementing members.
class Box {
    public var v: Int64 = 42
}

let g1 = viaInterface()
let g3 = viaOpenClass()
let g4 = viaProp()
let g5 = viaGeneric<Impl>()
let g6 = viaCompound()
let valid = viaOverload()
let viaIterator = readNext()
let viaParent = readParent(Inherited())
let validParent = readSafe(SafeChild())
let g2 = Box()

interface I {
    func get(): Int64
    prop p: Int64
    mut prop q: Int64
    static func sget(): Int64
}

class Impl <: I {
    public func get(): Int64 {
        g2.v
    }
    public prop p: Int64 {
        get() {
            g2.v
        }
    }
    public mut prop q: Int64 {
        get() {
            g2.v
        }
        set(_) {}
    }
    public static func sget(): Int64 {
        g2.v
    }
}

open class Base {
    public open func get(): Int64 {
        0
    }
}

class Derived <: Base {
    public override func get(): Int64 {
        g2.v
    }
}

func viaInterface(): Int64 {
    let i: I = Impl()
    i.get()
}

func viaOpenClass(): Int64 {
    let b: Base = Derived()
    b.get()
}

func viaProp(): Int64 {
    let i: I = Impl()
    i.p
}

func viaGeneric<T>(): Int64 where T <: I {
    T.sget()
}

func viaCompound(): Int64 {
    var i: I = Impl()
    i.q += 1
    return 1
}

interface Reader {
    func read(x: Int64): Int64
}

class ReaderImpl <: Reader {
    public func read(x: Int64): Int64 {
        x
    }
    public func read(x: String): Int64 {
        g2.v
    }
}

func viaOverload(): Int64 {
    let r: Reader = ReaderImpl()
    r.read(1)
}

class MyIter <: Iterator<Int64> {
    public func next(): Option<Int64> {
        Some(g2.v)
    }
}

func readNext(): Option<Int64> {
    let it: Iterator<Int64> = MyIter()
    it.next()
}

interface ParentReader<T> {
    func fetch(x: T): Int64
}

open class Parent<T> {
    public func fetch(x: String): Int64 {
        0
    }
    public func fetch(x: T): Int64 {
        g2.v
    }
}

open class Middle <: Parent<Int64> {}

class Inherited <: Middle & ParentReader<Int64> {}

func readParent(r: ParentReader<Int64>): Int64 {
    r.fetch(1)
}

interface SafeReader {
    func fetch(x: Int64): Int64
}

open class SafeParent {
    public func fetch(x: String): Int64 {
        g2.v
    }
    public func fetch(x: Int64): Int64 {
        x
    }
}

class SafeChild <: SafeParent & SafeReader {}

func readSafe(r: SafeReader): Int64 {
    r.fetch(1)
}

main() {}

// ASSERT: scan global/static variable 'g2' is used before initialization during initializing 'g1'
// ASSERT: scan global/static variable 'g2' is used before initialization during initializing 'g3'
// ASSERT: scan global/static variable 'g2' is used before initialization during initializing 'g4'
// ASSERT: scan global/static variable 'g2' is used before initialization during initializing 'g5'
// ASSERT: scan global/static variable 'g2' is used before initialization during initializing 'g6'
// ASSERT: scan global/static variable 'g2' is used before initialization during initializing 'viaIterator'
// ASSERT: scan-1 global/static variable 'g2' is used before initialization during initializing 'viaParent'
// ASSERT: scan 7 errors generated
