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
 *      Regression coverage for issue 1474: tuple and enum
 *      reflective construction must use one validated snapshot.
 */

import std.reflect.*
import std.sync.*

struct TupleSnapWide {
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
    public init(w: TupleSnapWide) {
        a = w.a
        b = w.b
        c = w.c
        d = w.d
        e = w.e
    }
}

struct TupleSnapTiny {
    let x: Int64
    public init(x: Int64) {
        this.x = x
    }
}

public class TagA {
    public let label: String = "A"
    public init() {}
}

public class TagB {
    public let label: String = "B"
    public init() {}
}

enum TupleSnapEnum {
    | EWide(TupleSnapWide)
    | ETiny(TupleSnapTiny)
}

let tStop = AtomicBool(false)
let tCorrupt = AtomicInt64(0)
let tOk = AtomicInt64(0)
let tOther = AtomicInt64(0)

func tupleVictim(args: Array<Any>, tti: TupleTypeInfo): Unit {
    while (!tStop.load()) {
        try {
            let r = tti.construct(args)
            let fields = tti.destruct(r)
            match (fields[1]) {
                case w: TupleSnapWide =>
                    if (w.a != 0x1122334455667788 || w.e != 4) {
                        tCorrupt.fetchAdd(1)
                    } else {
                        tOk.fetchAdd(1)
                    }
                case _ => tCorrupt.fetchAdd(1)
            }
        } catch (_: IllegalTypeException) {
            ()
        } catch (_: InfoNotFoundException) {
            ()
        } catch (_: InvocationTargetException) {
            ()
        } catch (_: Exception) {
            tOther.fetchAdd(1)
        }
    }
}

func enumVictim(args: Array<Any>, ctor: EnumConstructorInfo): Unit {
    while (!tStop.load()) {
        try {
            match (ctor.apply(args)) {
                case e: TupleSnapEnum => match (e) {
                    case EWide(w) =>
                        if (w.a != 0x1122334455667788 || w.e != 4) {
                            tCorrupt.fetchAdd(1)
                        } else {
                            tOk.fetchAdd(1)
                        }
                    case _ => tCorrupt.fetchAdd(1)
                }
                case _ => tCorrupt.fetchAdd(1)
            }
        } catch (_: IllegalTypeException) {
            ()
        } catch (_: InfoNotFoundException) {
            ()
        } catch (_: InvocationTargetException) {
            ()
        } catch (_: Exception) {
            tOther.fetchAdd(1)
        }
    }
}

func refTupleVictim(args: Array<Any>, tti: TupleTypeInfo): Unit {
    while (!tStop.load()) {
        try {
            let built = tti.construct(args)
            let elems = tti.destruct(built)
            if (elems[0] is TagB) {
                tCorrupt.fetchAdd(1)
            } else if (elems[0] is TagA) {
                tOk.fetchAdd(1)
            } else {
                tCorrupt.fetchAdd(1)
            }
        } catch (_: IllegalTypeException) {
            ()
        } catch (_: InfoNotFoundException) {
            ()
        } catch (_: Exception) {
            tOther.fetchAdd(1)
        }
    }
}

@Test
class ReflectTupleEnumSnapshotTest {

    @TestCase
    func concurrentMutationCannotCorruptTupleConstruct(): Unit {
        tStop.store(false)
        tCorrupt.store(0)
        tOk.store(0)
        tOther.store(0)
        let wide = TupleSnapWide(0x1122334455667788, 1, 2, 3, 4)
        let tiny = TupleSnapTiny(7)
        let t0 = (wide, wide)
        let tti: TupleTypeInfo = match (TypeInfo.of(t0)) {
            case t: TupleTypeInfo => t
            case _ => throw Exception("unexpected tuple type info")
        }
        let sanity = tti.construct(Array<Any>(2, repeat: wide))
        let sf = tti.destruct(sanity)
        match (sf[1]) {
            case w: TupleSnapWide =>
                @Expect(w.a, 0x1122334455667788)
                @Expect(w.e, 4)
            case _ => throw Exception("unexpected tuple element type")
        }
        let args = Array<Any>(2, repeat: wide)
        let writer = spawn {
            var flip = false
            while (!tStop.load()) {
                args[1] = if (flip) {
                    wide
                } else {
                    tiny
                }
                flip = !flip
            }
        }
        let v1 = spawn { tupleVictim(args, tti) }
        let v2 = spawn { tupleVictim(args, tti) }
        var waited = 0
        while (tOk.load() < 500 && tCorrupt.load() == 0 && waited < 120000) {
            sleep(Duration.millisecond * 5)
            waited += 5
        }
        tStop.store(true)
        let _ = writer.get()
        let _ = v1.get()
        let _ = v2.get()
        println("snapshot stats: ok=${tOk.load()} corrupt=${tCorrupt.load()} other=${tOther.load()}")
        @Expect(tCorrupt.load(), 0)
        @Expect(tOther.load(), 0)
        @Expect(tOk.load() >= 500, true)
    }

    @TestCase
    func concurrentMutationCannotCorruptEnumConstruct(): Unit {
        tStop.store(false)
        tCorrupt.store(0)
        tOk.store(0)
        tOther.store(0)
        let wide = TupleSnapWide(0x1122334455667788, 1, 2, 3, 4)
        let tiny = TupleSnapTiny(7)
        let sample = TupleSnapEnum.EWide(wide)
        let eti: EnumTypeInfo = match (TypeInfo.of(sample)) {
            case e: EnumTypeInfo => e
            case _ => throw Exception("unexpected enum type info")
        }
        let ctor = eti.getConstructor("EWide", argsCount: 1)
        let args = Array<Any>(1, repeat: wide)
        let writer = spawn {
            var flip = false
            while (!tStop.load()) {
                args[0] = if (flip) {
                    wide
                } else {
                    tiny
                }
                flip = !flip
            }
        }
        let v1 = spawn { enumVictim(args, ctor) }
        let v2 = spawn { enumVictim(args, ctor) }
        var waited = 0
        while (tOk.load() < 500 && tCorrupt.load() == 0 && waited < 120000) {
            sleep(Duration.millisecond * 5)
            waited += 5
        }
        tStop.store(true)
        let _ = writer.get()
        let _ = v1.get()
        let _ = v2.get()
        println("snapshot stats: ok=${tOk.load()} corrupt=${tCorrupt.load()} other=${tOther.load()}")
        @Expect(tCorrupt.load(), 0)
        @Expect(tOther.load(), 0)
        @Expect(tOk.load() >= 500, true)
    }

    @TestCase
    func concurrentMutationCannotConfuseTupleReferenceSlot(): Unit {
        tStop.store(false)
        tCorrupt.store(0)
        tOk.store(0)
        tOther.store(0)
        let a = TagA()
        let b = TagB()
        let tti = TupleTypeInfo.of<(TagA, TagA)>()
        let args: Array<Any> = [a, a]
        let writer = spawn {
            var flip = false
            while (!tStop.load()) {
                args[0] = if (flip) { b } else { a }
                flip = !flip
            }
        }
        let v1 = spawn { refTupleVictim(args, tti) }
        let v2 = spawn { refTupleVictim(args, tti) }
        var waited = 0
        while (tOk.load() < 500 && tCorrupt.load() == 0 && waited < 120000) {
            sleep(Duration.millisecond * 5)
            waited += 5
        }
        tStop.store(true)
        let _ = writer.get()
        let _ = v1.get()
        let _ = v2.get()
        println("snapshot stats: ok=${tOk.load()} corrupt=${tCorrupt.load()} other=${tOther.load()}")
        @Expect(tCorrupt.load(), 0)
        @Expect(tOther.load(), 0)
        @Expect(tOk.load() >= 500, true)
    }
}
