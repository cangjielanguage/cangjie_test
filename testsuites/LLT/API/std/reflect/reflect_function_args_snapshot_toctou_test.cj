/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
// (CJNATIVE) EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// (CJNATIVE) RUN-EXEC-PIPE-0: %run %run_opt %output %run_utest_opt %run_args 2>&1

/*
 * Test description:
 *      Regression coverage for issue 1473: reflective function and
 *      class-construction entry points must validate and marshal one
 *      argument snapshot.
 */

import std.reflect.*
import std.sync.*

public struct ReflectFnWide {
    let a: Int64
    let b: Int64
    let c: Int64
    let d: Int64
    let e: Int64
    public init(a: Int64, b: Int64, c: Int64, d: Int64, e: Int64) {
        this.a = a
        this.b = b
        this.c = c
        this.d = d
        this.e = e
    }
    public init(w: ReflectFnWide) {
        a = w.a
        b = w.b
        c = w.c
        d = w.d
        e = w.e
    }
}

public struct ReflectFnTiny {
    let x: Int64
    public init(x: Int64) {
        this.x = x
    }
}

class ReflectFnClass {
    public init() {}
    public func instApply(w: ReflectFnWide): Int64 {
        w.a
    }
    public func instGeneric<T>(w: ReflectFnWide): Int64 {
        w.a
    }
    public static func statApply(w: ReflectFnWide): Int64 {
        w.a
    }
    public static func statGeneric<T>(w: ReflectFnWide): Int64 {
        w.a
    }
}

class ReflectCtorClass {
    public let v: Int64
    public init(w: ReflectFnWide) {
        v = w.a
    }
}

public func reflectFnGlobal(w: ReflectFnWide): Int64 {
    w.a
}

public func reflectFnGlobalGeneric<T>(w: ReflectFnWide): Int64 {
    w.a
}

func reflectFnType(w: ReflectFnWide): Int64 {
    w.a
}

let fnSnapStop = AtomicBool(false)
let fnSnapCorrupt = AtomicInt64(0)
let fnSnapOk = AtomicInt64(0)
let fnSnapOther = AtomicInt64(0)

func fnSnapVictim(call: (Array<Any>) -> Any, args: Array<Any>, expected: Int64): Unit {
    while (!fnSnapStop.load()) {
        try {
            match (call(args)) {
                case v: Int64 =>
                    if (v != expected) {
                        fnSnapCorrupt.fetchAdd(1)
                    } else {
                        fnSnapOk.fetchAdd(1)
                    }
                case _ => fnSnapCorrupt.fetchAdd(1)
            }
        } catch (_: IllegalTypeException) {
            () // racer's smaller box visible at snapshot time: benign retry
        } catch (_: InfoNotFoundException) {
            ()
        } catch (_: Exception) {
            fnSnapOther.fetchAdd(1)
        }
    }
}

func runFnSnapshotRace(call: (Array<Any>) -> Any, expected: Int64): Unit {
    fnSnapStop.store(false)
    fnSnapCorrupt.store(0)
    fnSnapOk.store(0)
    fnSnapOther.store(0)
    let wide = ReflectFnWide(0x1122334455667788, 1, 2, 3, 4)
    let tiny = ReflectFnTiny(7)
    let args = Array<Any>(1, repeat: wide)
    let writer = spawn {
        var flip = false
        while (!fnSnapStop.load()) {
            args[0] = if (flip) { wide } else { tiny }
            flip = !flip
        }
    }
    let v1 = spawn { fnSnapVictim(call, args, expected) }
    let v2 = spawn { fnSnapVictim(call, args, expected) }
    var waited = 0
    while (fnSnapOk.load() < 500 && fnSnapCorrupt.load() == 0 && waited < 120000) {
        sleep(Duration.millisecond * 5)
        waited += 5
    }
    fnSnapStop.store(true)
    let _ = writer.get()
    let _ = v1.get()
    let _ = v2.get()
    println("function snapshot stats: ok=${fnSnapOk.load()} corrupt=${fnSnapCorrupt.load()} other=${fnSnapOther.load()}")
    @Expect(fnSnapCorrupt.load(), 0)
    @Expect(fnSnapOther.load(), 0)
    @Expect(fnSnapOk.load() >= 500, true)
}

@Test
class ReflectFunctionArgsSnapshotToctouTest {
    @TestCase
    func concurrentMutationCannotCorruptClassConstruct(): Unit {
        let wide = ReflectFnWide(0x1122334455667788, 1, 2, 3, 4)
        let ti = ClassTypeInfo.of<ReflectCtorClass>()
        runFnSnapshotRace({args => match (ti.construct(args)) {
            case c: ReflectCtorClass => c.v
            case _ => -1
        }}, wide.a)
    }

    @TestCase
    func concurrentMutationCannotCorruptFunctionTypeApply(): Unit {
        let wide = ReflectFnWide(0x1122334455667788, 1, 2, 3, 4)
        let f: (ReflectFnWide) -> Int64 = reflectFnType
        let info = FunctionTypeInfo.of(f)
        runFnSnapshotRace({args => info.apply(f, args)}, wide.a)
    }

    @TestCase
    func concurrentMutationCannotCorruptInstanceFunctionApply(): Unit {
        let wide = ReflectFnWide(0x1122334455667788, 1, 2, 3, 4)
        let ti = ClassTypeInfo.of<ReflectFnClass>()
        let instance = ReflectFnClass()
        let fn = ti.getInstanceFunction("instApply", [TypeInfo.of<ReflectFnWide>()])
        runFnSnapshotRace({args => fn.apply(instance, args)}, wide.a)
    }

    @TestCase
    func concurrentMutationCannotCorruptInstanceGenericFunctionApply(): Unit {
        let wide = ReflectFnWide(0x1122334455667788, 1, 2, 3, 4)
        let ti = ClassTypeInfo.of<ReflectFnClass>()
        let instance = ReflectFnClass()
        let fn = ti.getInstanceFunctions("instGeneric")[0]
        runFnSnapshotRace({args => fn.apply(instance, [TypeInfo.of<String>()], args)}, wide.a)
    }

    @TestCase
    func concurrentMutationCannotCorruptStaticFunctionApply(): Unit {
        let wide = ReflectFnWide(0x1122334455667788, 1, 2, 3, 4)
        let ti = ClassTypeInfo.of<ReflectFnClass>()
        let fn = ti.getStaticFunction("statApply", [TypeInfo.of<ReflectFnWide>()])
        runFnSnapshotRace({args => fn.apply(TypeInfo.of<ReflectFnClass>(), args)}, wide.a)
    }

    @TestCase
    func concurrentMutationCannotCorruptStaticGenericFunctionApply(): Unit {
        let wide = ReflectFnWide(0x1122334455667788, 1, 2, 3, 4)
        let ti = ClassTypeInfo.of<ReflectFnClass>()
        let fn = ti.getStaticFunctions("statGeneric")[0]
        runFnSnapshotRace({args => fn.apply(TypeInfo.of<ReflectFnClass>(), [TypeInfo.of<String>()], args)}, wide.a)
    }

    @TestCase
    func concurrentMutationCannotCorruptGlobalFunctionApply(): Unit {
        let wide = ReflectFnWide(0x1122334455667788, 1, 2, 3, 4)
        let pkg = PackageInfo.get("default")
        let fn = pkg.getFunction("reflectFnGlobal", [TypeInfo.of<ReflectFnWide>()])
        runFnSnapshotRace({args => fn.apply(args)}, wide.a)
    }

    @TestCase
    func concurrentMutationCannotCorruptGlobalGenericFunctionApply(): Unit {
        let wide = ReflectFnWide(0x1122334455667788, 1, 2, 3, 4)
        let pkg = PackageInfo.get("default")
        let fn = pkg.getFunctions("reflectFnGlobalGeneric")[0]
        runFnSnapshotRace({args => fn.apply([TypeInfo.of<String>()], args)}, wide.a)
    }
}
