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
 *      Regression coverage for issue 1473: reflective argument
 *      validation and native marshalling must use the same snapshot.
 */

import std.reflect.*
import std.sync.*

struct SnapshotWide {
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
    public init(w: SnapshotWide) {
        a = w.a
        b = w.b
        c = w.c
        d = w.d
        e = w.e
    }
}

struct SnapshotTiny {
    let x: Int64
    public init(x: Int64) {
        this.x = x
    }
}

let snapStop = AtomicBool(false)
let snapCorrupt = AtomicInt64(0)
let snapOk = AtomicInt64(0)
let snapOther = AtomicInt64(0)

func snapVictim(args: Array<Any>, ctor: ConstructorInfo): Unit {
    while (!snapStop.load()) {
        try {
            let r = ctor.apply(args)
            match (r) {
                case w: SnapshotWide =>
                    if (w.a != 0x1122334455667788 || w.b != 1 || w.c != 2 || w.d != 3 || w.e != 4) {
                        snapCorrupt.fetchAdd(1)
                    } else {
                        snapOk.fetchAdd(1)
                    }
                case _ => snapCorrupt.fetchAdd(1)
            }
        } catch (_: IllegalTypeException) {
            () // racer's smaller box visible at gate time: benign retry
        } catch (_: InfoNotFoundException) {
            ()
        } catch (_: Exception) {
            snapOther.fetchAdd(1)
        }
    }
}

func snapConstructVictim(args: Array<Any>, ti: StructTypeInfo): Unit {
    while (!snapStop.load()) {
        try {
            match (ti.construct(args)) {
                case w: SnapshotWide =>
                    if (w.a != 0x1122334455667788 || w.b != 1 || w.c != 2 || w.d != 3 || w.e != 4) {
                        snapCorrupt.fetchAdd(1)
                    } else {
                        snapOk.fetchAdd(1)
                    }
                case _ => snapCorrupt.fetchAdd(1)
            }
        } catch (_: IllegalTypeException) {
            ()
        } catch (_: InfoNotFoundException) {
            ()
        } catch (_: Exception) {
            snapOther.fetchAdd(1)
        }
    }
}

@Test
class ReflectArgsSnapshotToctouTest {
    @TestCase
    func concurrentMutationCannotCorruptMarshalledStruct(): Unit {
        snapStop.store(false)
        snapCorrupt.store(0)
        snapOk.store(0)
        snapOther.store(0)
        let wide = SnapshotWide(0x1122334455667788, 1, 2, 3, 4)
        let ti = StructTypeInfo.of<SnapshotWide>()
        let ctor = ti.getConstructor([TypeInfo.of<SnapshotWide>()])
        let sanity = (ctor.apply(Array<Any>(1, repeat: wide)) as SnapshotWide).getOrThrow()
        @Expect(sanity.a, 0x1122334455667788)
        @Expect(sanity.e, 4)

        let args = Array<Any>(1, repeat: wide)
        let tiny = SnapshotTiny(7)
        let writer = spawn {
            var flip = false
            while (!snapStop.load()) {
                args[0] = if (flip) {
                    wide
                } else {
                    tiny
                }
                flip = !flip
            }
        }
        let v1 = spawn { snapVictim(args, ctor) }
        let v2 = spawn { snapVictim(args, ctor) }
        var waited = 0
        while (snapOk.load() < 500 && snapCorrupt.load() == 0 && waited < 120000) {
            sleep(Duration.millisecond * 5)
            waited += 5
        }
        snapStop.store(true)
        let _ = writer.get()
        let _ = v1.get()
        let _ = v2.get()
        println("snapshot stats: ok=${snapOk.load()} corrupt=${snapCorrupt.load()} other=${snapOther.load()}")
        @Expect(snapCorrupt.load(), 0)
        @Expect(snapOther.load(), 0)
        @Expect(snapOk.load() >= 500, true)
    }

    @TestCase
    func concurrentMutationCannotCorruptStructConstruct(): Unit {
        snapStop.store(false)
        snapCorrupt.store(0)
        snapOk.store(0)
        snapOther.store(0)
        let wide = SnapshotWide(0x1122334455667788, 1, 2, 3, 4)
        let tiny = SnapshotTiny(7)
        let ti = StructTypeInfo.of<SnapshotWide>()
        let sanity = (ti.construct(Array<Any>(1, repeat: wide)) as SnapshotWide).getOrThrow()
        @Expect(sanity.a, 0x1122334455667788)
        @Expect(sanity.e, 4)
        let args = Array<Any>(1, repeat: wide)
        let writer = spawn {
            var flip = false
            while (!snapStop.load()) {
                args[0] = if (flip) { wide } else { tiny }
                flip = !flip
            }
        }
        let v1 = spawn { snapConstructVictim(args, ti) }
        let v2 = spawn { snapConstructVictim(args, ti) }
        var waited = 0
        while (snapOk.load() < 500 && snapCorrupt.load() == 0 && waited < 120000) {
            sleep(Duration.millisecond * 5)
            waited += 5
        }
        snapStop.store(true)
        let _ = writer.get()
        let _ = v1.get()
        let _ = v2.get()
        println("snapshot stats: ok=${snapOk.load()} corrupt=${snapCorrupt.load()} other=${snapOther.load()}")
        @Expect(snapCorrupt.load(), 0)
        @Expect(snapOther.load(), 0)
        @Expect(snapOk.load() >= 500, true)
    }
}
