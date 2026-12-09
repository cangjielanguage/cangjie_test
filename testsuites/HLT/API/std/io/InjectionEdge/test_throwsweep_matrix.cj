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
import std.unittest.*
import std.unittest.testmacro.*

class SweepReader <: InputStream {
    let data: Array<Byte>
    let throwAtCall: Int64
    public var calls: Int64 = 0
    public var served: Int64 = 0
    init(data: Array<Byte>, throwAtCall: Int64) {
        this.data = data
        this.throwAtCall = throwAtCall
    }
    public func read(buffer: Array<Byte>): Int64 {
        calls += 1
        if (calls == throwAtCall) {
            throw IOException("sweep-boom")
        }
        if (served >= data.size) {
            return 0
        }
        var take = 1
        if (take > buffer.size) {
            take = buffer.size
        }
        for (i in 0..take) {
            buffer[i] = data[served + i]
        }
        served += take
        take
    }
}

class SweepWriter <: OutputStream {
    let throwAtCall: Int64
    public var calls: Int64 = 0
    public var delivered: ArrayList<Byte>
    init(throwAtCall: Int64) {
        this.throwAtCall = throwAtCall
        this.delivered = ArrayList<Byte>()
    }
    public func write(buffer: Array<Byte>): Unit {
        calls += 1
        if (calls == throwAtCall) {
            throw IOException("sweep-w-boom")
        }
        for (x in buffer) {
            delivered.add(x)
        }
    }
    public func flush(): Unit {}
}

func isPrefixS(prefix: Array<Byte>, full: Array<Byte>): Bool {
    if (prefix.size > full.size) {
        return false
    }
    for (i in 0..prefix.size) {
        if (prefix[i] != full[i]) {
            return false
        }
    }
    true
}

func strOfS(b: Array<Byte>): String {
    String.fromUtf8(b)
}

@Test
class TestThrowSweepMatrix {
    @TestCase
    func copySweepPrefixConservation(): Unit {
        let data = "ABCDEFGHIJ".toArray()
        var ok = true
        for (k in 1..=7) {
            let src = SweepReader(data, k)
            let dst = ByteBuffer()
            var threw = false
            try {
                let _ = copy(src, to: dst)
            } catch (e: Exception) {
                threw = true
            }
            let d = dst.bytes()
            if (!threw || d.size != src.served || !isPrefixS(d, data)) {
                ok = false
            }
        }
        @Expect(ok, true)
    }

    @TestCase
    func bisSweepPrefixConservation(): Unit {
        let data = "ABCDEFGHIJ".toArray()
        var ok = true
        for (k in 1..=7) {
            let bis = BufferedInputStream(SweepReader(data, k), 4)
            var acc = ArrayList<Byte>()
            var threw = false
            while (true) {
                let b = Array<Byte>(8, repeat: 0)
                var n = 0
                var t = false
                try {
                    n = bis.read(b)
                } catch (e: Exception) {
                    t = true
                }
                if (t) {
                    threw = true
                    break
                }
                if (n == 0) {
                    break
                }
                for (i in 0..n) {
                    acc.add(b[i])
                }
            }
            let got = acc.toArray()
            if (!threw || !isPrefixS(got, data)) {
                ok = false
            }
        }
        @Expect(ok, true)
    }

    @TestCase
    func chainSweepFullIntegrity(): Unit {
        let data = "PQRST".toArray()
        var ok = true
        for (k in 1..=5) {
            let ch = ChainedInputStream([
                ByteBuffer("a".toArray()), SweepReader(data, k), ByteBuffer("c".toArray())
            ])
            var acc = ArrayList<Byte>()
            var threw = false
            while (true) {
                let b = Array<Byte>(8, repeat: 0)
                var n = 0
                var t = false
                try {
                    n = ch.read(b)
                } catch (e: Exception) {
                    t = true
                }
                if (t) {
                    threw = true
                    continue
                }
                if (n == 0) {
                    break
                }
                for (i in 0..n) {
                    acc.add(b[i])
                }
            }
            let want = Array<Byte>(7, repeat: 0)
            want[0] = 97
            for (i in 0..5) {
                want[1 + i] = data[i]
            }
            want[6] = 99
            if (!threw || strOfS(acc.toArray()) != strOfS(want)) {
                ok = false
            }
        }
        @Expect(ok, true)
    }

    @TestCase
    func multiSweepDeterministicThrowPoints(): Unit {
        var ok = true
        for (k in 1..=7) {
            let t1 = ByteBuffer()
            let t3 = ByteBuffer()
            let multi = MultiOutputStream([t1, SweepWriter(k), t3])
            var threwAt = 0
            for (i in 1..=7) {
                var t = false
                try {
                    multi.write([UInt8(64 + i)])
                } catch (e: Exception) {
                    t = true
                }
                if (t) {
                    threwAt = i
                    break
                }
            }
            if (threwAt != k || t1.bytes().size != k || t3.bytes().size != k - 1) {
                ok = false
            }
        }
        @Expect(ok, true)
    }

    @TestCase
    func bosSweepPendingRetainedAndRetryDelivers(): Unit {
        var ok = true
        for (k in 1..=6) {
            let w = SweepWriter(k)
            let bos = BufferedOutputStream(w, 64)
            var threwAt = 0
            for (i in 1..=6) {
                var t = false
                try {
                    bos.writeByte(UInt8(64 + i))
                    bos.flush()
                } catch (e: Exception) {
                    t = true
                }
                if (t) {
                    threwAt = i
                    break
                }
            }
            var before = w.delivered.toArray().size
            var retryThrew = false
            try {
                bos.writeByte(90)
                bos.flush()
            } catch (e: Exception) {
                retryThrew = true
            }
            before = w.delivered.toArray().size
            if (threwAt != k || before != k + 1 || retryThrew) {
                ok = false
            }
        }
        @Expect(ok, true)
    }

    @TestCase
    func swSweepPendingRetainedAndRetryDelivers(): Unit {
        var ok = true
        for (k in 1..=6) {
            let w = SweepWriter(k)
            let sw = StringWriter(w)
            var threwAt = 0
            for (i in 1..=6) {
                var t = false
                try {
                    sw.write("x")
                    sw.flush()
                } catch (e: Exception) {
                    t = true
                }
                if (t) {
                    threwAt = i
                    break
                }
            }
            var retryThrew = false
            try {
                sw.write("Z")
                sw.flush()
            } catch (e: Exception) {
                retryThrew = true
            }
            if (threwAt != k || retryThrew || w.delivered.toArray().size != k + 1) {
                ok = false
            }
        }
        @Expect(ok, true)
    }

    @TestCase
    func srSweepNoCrashAndPrefixOnly(): Unit {
        let text = "你好世界X"
        let data = text.toArray()
        var ok = true
        for (k in 1..=7) {
            let sr = StringReader(SweepReader(data, k))
            var acc = ""
            var threw = false
            while (true) {
                var line: Option<String> = None
                var t = false
                try {
                    line = sr.readln()
                } catch (e: Exception) {
                    t = true
                }
                if (t) {
                    threw = true
                    break
                }
                if (line == None) {
                    break
                }
                acc += line.getOrThrow()
            }
            if (!threw || !text.startsWith(acc)) {
                ok = false
            }
        }
        @Expect(ok, true)
    }
}
