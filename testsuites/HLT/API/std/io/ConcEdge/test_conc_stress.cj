/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC: %compiler %cmp_opt %f -o %output %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args 

import std.io.*
import std.collection.*
import std.sync.*
import std.time.*
import std.unittest.*
import std.unittest.testmacro.*


const CW: Int64 = 4
const COPS: Int64 = 300

func waitForC(done: AtomicInt64, want: Int64): Bool {
    let deadline = DateTime.now() + Duration.second * 30
    while (done.load() < want && DateTime.now() < deadline) {
        sleep(Duration.millisecond * 20)
    }
    done.load() == want
}

@Test
class TestConcStress {
    @TestCase
    func sharedBosSurvives(): Unit {
        let sink = ByteBuffer()
        let bos = BufferedOutputStream(sink, 16)
        let done = AtomicInt64(0)
        for (_ in 0..CW) {
            spawn {
                for (_ in 0..COPS) {
                    try {
                        bos.writeByte(UInt8(65))
                        bos.flush()
                    } catch (e: Exception) { }
                }
                done.fetchAdd(1)
            }
        }
        @Expect(waitForC(done, CW), true)
        var bosFinal = -1
        var bosThrew = ""
        try {
            bosFinal = sink.bytes().size
        } catch (e: Exception) {
            bosThrew = e.toString()
        }
        println("OBS cc-bos-final=${bosFinal} threw=${bosThrew} expect=${CW * COPS} (loss/observer-throw non-deterministic, evidence in issues/13)")
    }

    @TestCase
    func sharedBisSurvives(): Unit {
        let bb = ByteBuffer()
        for (i in 0..1500) {
            bb.writeByte(UInt8(1 + i % 250))
        }
        bb.seek(SeekPosition.Begin(0))
        let bis = BufferedInputStream(bb, 8)
        let done = AtomicInt64(0)
        for (_ in 0..CW) {
            spawn {
                while (true) {
                    try {
                        let b = bis.readByte()
                        if (b == None) {
                            break
                        }
                    } catch (e: Exception) {
                        break
                    }
                }
                done.fetchAdd(1)
            }
        }
        @Expect(waitForC(done, CW), true)
    }

    @TestCase
    func sharedByteBufferSurvives(): Unit {
        let bb = ByteBuffer()
        let done = AtomicInt64(0)
        for (_ in 0..CW) {
            spawn {
                for (_ in 0..COPS) {
                    try {
                        bb.write("abcdefgh".toArray())
                        bb.seek(SeekPosition.Begin(0))
                        let b = Array<Byte>(8, repeat: 0)
                        let _ = bb.read(b)
                    } catch (e: Exception) { }
                }
                done.fetchAdd(1)
            }
        }
        @Expect(waitForC(done, CW), true)
    }

    @TestCase
    func sharedStringWriterSurvives(): Unit {
        let sink = ByteBuffer()
        let sw = StringWriter(sink)
        let done = AtomicInt64(0)
        for (_ in 0..CW) {
            spawn {
                for (_ in 0..COPS) {
                    try {
                        sw.write("ab")
                        sw.flush()
                    } catch (e: Exception) { }
                }
                done.fetchAdd(1)
            }
        }
        @Expect(waitForC(done, CW), true)
        var lenOk = false
        var lenThrew = ""
        try {
            lenOk = sink.bytes().size >= CW * COPS
        } catch (e: Exception) {
            lenThrew = e.toString()
        }
        println("OBS cc-sw-len-ok=${lenOk} threw=${lenThrew}")
    }


    @TestCase
    func sharedMultiSurvives(): Unit {
        let t1 = ByteBuffer()
        let t2 = ByteBuffer()
        let multi = MultiOutputStream([t1, t2])
        let done = AtomicInt64(0)
        for (_ in 0..CW) {
            spawn {
                for (_ in 0..COPS) {
                    try {
                        multi.write("xy".toArray())
                    } catch (e: Exception) { }
                }
                done.fetchAdd(1)
            }
        }
        @Expect(waitForC(done, CW), true)
        var mLen1 = -1
        var mLen2 = -1
        var mThrew = ""
        try {
            mLen1 = t1.bytes().size
            mLen2 = t2.bytes().size
        } catch (e: Exception) {
            mThrew = e.toString()
        }
        println("OBS cc-multi-t1=${mLen1} t2=${mLen2} threw=${mThrew}")
    }
}
