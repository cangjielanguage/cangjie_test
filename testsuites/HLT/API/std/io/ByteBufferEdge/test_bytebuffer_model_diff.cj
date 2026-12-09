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


class ModelBBM {
    var data: ArrayList<Byte>
    public var pos: Int64 = 0
    init(src: Array<Byte>) {
        this.data = ArrayList<Byte>()
        for (x in src) {
            data.add(x)
        }
    }
    func length(): Int64 {
        data.size
    }
    func write(b: Array<Byte>): Unit {
        if (pos > data.size) {
            while (data.size < pos) {
                data.add(0)
            }
        }
        for (x in b) {
            data.add(x)
        }
    }
    func read(k: Int64): Int64 {
        if (k == 0 && pos != data.size) {
            return -1
        }
        if (pos > data.size) {
            return -1
        }
        if (pos == data.size) {
            return 0
        }
        var n = data.size - pos
        if (n > k) {
            n = k
        }
        pos += n
        n
    }
    func seekBegin(p: Int64): Int64 {
        if (p < 0) {
            return -2
        }
        pos = p
        p
    }
    func seekCurrent(d: Int64): Int64 {
        if (pos + d < 0) {
            return -2
        }
        pos += d
        pos
    }
    func seekEnd(d: Int64): Int64 {
        if (data.size + d < 0) {
            return -2
        }
        pos = data.size + d
        pos
    }
    func setLength(l: Int64): Bool {
        if (l < 0) {
            return false
        }
        while (data.size < l) {
            data.add(0)
        }
        while (data.size > l) {
            data.remove(data.size - 1..data.size)
        }
        if (pos > l) {
            pos = l
        }
        true
    }
    func clear(): Unit {
        while (data.size > 0) {
            data.remove(data.size - 1..data.size)
        }
        pos = 0
    }
    func unread(): Array<Byte> {
        if (pos > data.size || pos < 0) {
            return Array<Byte>()
        }
        data.toArray().slice(pos, data.size - pos)
    }
    func region(n: Int64): Array<Byte> {
        let all = data.toArray()
        let start = pos - n
        if (start < 0 || n < 0) {
            return Array<Byte>()
        }
        all.slice(start, n)
    }
}

func bytesEqM(a: Array<Byte>, b: Array<Byte>): Bool {
    if (a.size != b.size) {
        return false
    }
    for (i in 0..a.size) {
        if (a[i] != b[i]) {
            return false
        }
    }
    true
}

class ProbeBytesM {
    public var threw: Bool = false
    public var value: Array<Byte> = Array<Byte>()
}

func probeBytesM(fn: () -> Array<Byte>): ProbeBytesM {
    let r = ProbeBytesM()
    try {
        r.value = fn()
    } catch (e: Exception) {
        r.threw = true
    }
    r
}

func runModelDiff(seed: Int64, opsPerSeed: Int64): Int64 {
    var mismatches = 0
    var s = seed
    let data = Array<Byte>(16, repeat: 0)
    for (i in 0..16) {
        s = (s * 1103515245 + 12345) & 0x7FFFFFFF
        data[i] = UInt8(s & 0xFF)
    }
    let bb = ByteBuffer(data)
    let m = ModelBBM(data)
    for (op in 0..opsPerSeed) {
        s = (s * 1103515245 + 12345) & 0x7FFFFFFF
        let choice = s % 100
        if (choice < 30) {
            let n = 1 + s % 20
            let buf = Array<Byte>(n, repeat: 0)
            for (i in 0..n) {
                s = (s * 1103515245 + 12345) & 0x7FFFFFFF
                buf[i] = UInt8(s & 0xFF)
            }
            var wthrew = false
            try {
                bb.write(buf)
            } catch (e: Exception) {
                wthrew = true
            }
            m.write(buf)
            if (wthrew) {
                mismatches += 1
            }
        } else if (choice < 55) {
            let k = s % 13
            let buf = Array<Byte>(k, repeat: 0)
            var n = Int64.Min
            var threwIae = false
            var threwOther = false
            try {
                n = bb.read(buf)
            } catch (e: IllegalArgumentException) {
                threwIae = true
            } catch (e: Exception) {
                threwOther = true
            }
            let mn = m.read(k)
            if (mn == -1) {
                if (!threwIae || threwOther) {
                    mismatches += 1
                }
            } else if (threwIae || threwOther || n != mn) {
                mismatches += 1
            } else if (n > 0) {
                let expect = m.region(n)
                for (i in 0..n) {
                    if (buf[i] != expect[i]) {
                        mismatches += 1
                        break
                    }
                }
            }
        } else if (choice < 65) {
            let d = (s % 40) - 20
            var ret = Int64.Min
            var threwIoe = false
            var threwOther = false
            try {
                ret = bb.seek(SeekPosition.Begin(d))
            } catch (e: IOException) {
                threwIoe = true
            } catch (e: Exception) {
                threwOther = true
            }
            let mr = m.seekBegin(d)
            if (mr == -2) {
                if (!threwIoe || threwOther) {
                    mismatches += 1
                }
            } else if (threwIoe || threwOther || ret != mr) {
                mismatches += 1
            }
        } else if (choice < 75) {
            let d = (s % 30) - 15
            var ret = Int64.Min
            var threwIoe = false
            var threwOther = false
            try {
                ret = bb.seek(SeekPosition.Current(d))
            } catch (e: IOException) {
                threwIoe = true
            } catch (e: Exception) {
                threwOther = true
            }
            let mr = m.seekCurrent(d)
            if (mr == -2) {
                if (!threwIoe || threwOther) {
                    mismatches += 1
                }
            } else if (threwIoe || threwOther || ret != mr) {
                mismatches += 1
            }
        } else if (choice < 85) {
            let d = (s % 30) - 15
            var ret = Int64.Min
            var threwIoe = false
            var threwOther = false
            try {
                ret = bb.seek(SeekPosition.End(d))
            } catch (e: IOException) {
                threwIoe = true
            } catch (e: Exception) {
                threwOther = true
            }
            let mr = m.seekEnd(d)
            if (mr == -2) {
                if (!threwIoe || threwOther) {
                    mismatches += 1
                }
            } else if (threwIoe || threwOther || ret != mr) {
                mismatches += 1
            }
        } else if (choice < 95) {
            let l = s % 40
            var threwIae = false
            var threwOther = false
            try {
                bb.setLength(l)
            } catch (e: IllegalArgumentException) {
                threwIae = true
            } catch (e: Exception) {
                threwOther = true
            }
            let mok = m.setLength(l)
            if (threwOther || mok != !threwIae) {
                mismatches += 1
            }
        } else {
            var cthrew = false
            try {
                bb.clear()
            } catch (e: Exception) {
                cthrew = true
            }
            m.clear()
            if (cthrew) {
                mismatches += 1
            }
        }
        var stateOk = true
        if (bb.length != m.length()) {
            stateOk = false
        }
        if (bb.position != m.pos) {
            stateOk = false
        }
        if (bb.remainLength != m.length() - m.pos) {
            stateOk = false
        }
        if (m.pos <= m.length() && m.pos >= 0) {
            let real = probeBytesM { bb.bytes() }
            if (real.threw || !bytesEqM(real.value, m.unread())) {
                stateOk = false
            }
        } else {
            let real = probeBytesM { bb.bytes() }
            if (!real.threw) {
                stateOk = false
            }
        }
        if (!stateOk) {
            mismatches += 1
        }
    }
    mismatches
}

@Test
class TestByteBufferModelDiff {
    @TestCase
    func modelDiffSeed1(): Unit {
        @Expect(runModelDiff(1, 300), 0)
    }

    @TestCase
    func modelDiffSeed42(): Unit {
        @Expect(runModelDiff(42, 300), 0)
    }
}
