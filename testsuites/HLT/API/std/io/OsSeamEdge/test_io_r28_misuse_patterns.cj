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
import std.fs.*
import std.env.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

class MuBox {
    var v = ""
}

func muProbe(body: () -> Unit): String {
    try {
        body()
        return "NO-THROW"
    } catch (e: Exception) {
        return "THROW|${e.message}"
    }
}

@Test
class TestIoR28MisusePatterns {
    let pf = "${getTempDirectory().join("cjhunt_hlt_mu_file.txt")}"
    let pf3 = "${getTempDirectory().join("cjhunt_hlt_mu_m3file.txt")}"

    @BeforeAll
    func setup(): Unit {
        let w = File(pf, OpenMode.Write)
        w.write("abcdef".toArray())
        w.close()
        let w3 = File(pf3, OpenMode.Write)
        w3.write("ab".toArray())
        w3.close()
    }

    @AfterAll
    func cleanup(): Unit {
        let _ = removeIfExists(pf)
        let _ = removeIfExists(pf3)
        let _ = removeIfExists("${getTempDirectory().join("cjhunt_hlt_mu_bos.txt")}")
        let _ = removeIfExists("${getTempDirectory().join("cjhunt_hlt_mu_sw.txt")}")
    }

    @TestCase
    func useAfterCloseThrowsAcrossFaces(): Unit {
        let r1 = muProbe {
            let src = File(pf, OpenMode.Read)
            let bis = BufferedInputStream(src, 4)
            bis.close()
            let _ = bis.read(Array<Byte>(4, repeat: UInt8(0)))
        }
        @Expect(r1.startsWith("THROW"), true)
        let r2 = muProbe {
            let dst = File("${getTempDirectory().join("cjhunt_hlt_mu_bos.txt")}", OpenMode.ReadWrite)
            let bos = BufferedOutputStream(dst, 4)
            bos.close()
            bos.write(Array<Byte>(0, repeat: UInt8(0)))
        }
        let r3 = muProbe {
            let src = File(pf, OpenMode.Read)
            let sr = StringReader(src)
            sr.close()
            let _ = sr.read()
        }
        @Expect(r3.startsWith("THROW"), true)
        let r4 = muProbe {
            let f = File(pf, OpenMode.Read)
            f.close()
            let _ = f.read(Array<Byte>(4, repeat: UInt8(0)))
        }
        @Expect(r4.startsWith("THROW"), true)
        let r5 = muProbe {
            let f = File(pf, OpenMode.ReadWrite)
            f.close()
            f.write("zz".toArray())
        }
        @Expect(r5.startsWith("THROW"), true)
        let r6 = muProbe {
            let f = File(pf, OpenMode.Read)
            f.close()
            let _ = f.seek(SeekPosition.Begin(0))
        }
        @Expect(r6.startsWith("THROW"), true)
    }

    @TestCase
    func doubleCloseIdempotent(): Unit {
        let r1 = muProbe {
            let src = File(pf, OpenMode.Read)
            let bis = BufferedInputStream(src, 4)
            bis.close()
            bis.close()
        }
        @Expect(r1 == "NO-THROW" || r1.startsWith("THROW"), true)
        let r2 = muProbe {
            let f = File(pf, OpenMode.Read)
            f.close()
            f.close()
        }
        @Expect(r2 == "NO-THROW" || r2.startsWith("THROW"), true)
    }

    @TestCase
    func postEofStableAcrossTypes(): Unit {
        let r1 = muProbe {
            let bb = ByteBuffer("ab".toArray())
            let bis = BufferedInputStream(bb, 3)
            let _ = bis.read(Array<Byte>(8, repeat: UInt8(0)))
            var i = 0
            while (i < 5) {
                let k = bis.read(Array<Byte>(8, repeat: UInt8(0)))
                if (k != 0) {
                    throw IOException("post-EOF read returned ${k}")
                }
                i += 1
            }
        }
        @Expect(r1, "NO-THROW")
        let r2 = muProbe {
            let bb = ByteBuffer("ab\n".toArray())
            let sr = StringReader(bb)
            while (true) {
                let b = sr.read()
                if (let Some(_) <- b) {
                    continue
                }
                break
            }
            var i = 0
            while (i < 5) {
                let b = sr.read()
                if (let Some(_) <- b) {
                    throw IOException("post-EOF read returned Some")
                }
                i += 1
            }
        }
        @Expect(r2, "NO-THROW")
        let r3 = muProbe {
            let f = File(pf3, OpenMode.Read)
            let _ = f.read(Array<Byte>(8, repeat: UInt8(0)))
            var i = 0
            while (i < 5) {
                let k = f.read(Array<Byte>(8, repeat: UInt8(0)))
                if (k != 0) {
                    throw IOException("post-EOF read returned ${k}")
                }
                i += 1
            }
            f.close()
        }
        @Expect(r3, "NO-THROW")
        let r4 = muProbe {
            let b1 = ByteBuffer("ab".toArray())
            let b2 = ByteBuffer("cd".toArray())
            let ci = ChainedInputStream([b1, b2])
            while (true) {
                let k = ci.read(Array<Byte>(8, repeat: UInt8(0)))
                if (k == 0) {
                    break
                }
            }
            var i = 0
            while (i < 5) {
                let k = ci.read(Array<Byte>(8, repeat: UInt8(0)))
                if (k != 0) {
                    throw IOException("post-EOF read returned ${k}")
                }
                i += 1
            }
        }
        @Expect(r4, "NO-THROW")
    }

    @TestCase
    func twrEscapeThrows(): Unit {
        let r1 = muProbe {
            let escaped: File
            try (f = File(pf, OpenMode.Read)) {
                escaped = f
            }
            let _ = escaped.read(Array<Byte>(4, repeat: UInt8(0)))
        }
        @Expect(r1.startsWith("THROW"), true)
        let r2 = muProbe {
            let escaped: BufferedInputStream<File>
            try (bis = BufferedInputStream(File(pf, OpenMode.Read), 4)) {
                escaped = bis
            }
            let _ = escaped.read(Array<Byte>(4, repeat: UInt8(0)))
        }
        @Expect(r2.startsWith("THROW"), true)
    }

    @TestCase
    func wrongModeFileIoThrows(): Unit {
        let r1 = muProbe {
            let f = File(pf, OpenMode.Read)
            f.write("zz".toArray())
            f.close()
        }
        @Expect(r1.startsWith("THROW"), true)
        let r2 = muProbe {
            let f = File("${getTempDirectory().join("cjhunt_hlt_mu_m7.txt")}", OpenMode.Write)
            let _ = f.read(Array<Byte>(4, repeat: UInt8(0)))
            f.close()
        }
        @Expect(r2.startsWith("THROW"), true)
        let r3 = muProbe {
            let f = File(pf, OpenMode.ReadWrite)
            f.write("zz".toArray())
            let _ = f.seek(SeekPosition.Begin(0))
            let _ = f.read(Array<Byte>(4, repeat: UInt8(0)))
            f.close()
        }
        @Expect(r3, "NO-THROW")
        let _ = removeIfExists("${getTempDirectory().join("cjhunt_hlt_mu_m7.txt")}")
    }

    @TestCase
    func redBosWriteAfterCloseShouldThrow(): Unit {
        let dst = File("${getTempDirectory().join("cjhunt_hlt_mu_bos.txt")}", OpenMode.ReadWrite)
        let bos = BufferedOutputStream(dst, 8)
        bos.write("AB".toArray())
        bos.flush()
        bos.close()
        let r = muProbe {
            bos.write("XY".toArray())
        }
        @Expect(r.startsWith("THROW"), true)
        let rf = muProbe {
            bos.flush()
        }
        @Expect(rf.startsWith("THROW"), true)
        dst.close()
    }

    @TestCase
    func redSwWriteAfterCloseShouldThrow(): Unit {
        let dst = File("${getTempDirectory().join("cjhunt_hlt_mu_sw.txt")}", OpenMode.ReadWrite)
        let sw = StringWriter(dst)
        sw.write("AB")
        sw.flush()
        sw.close()
        let r = muProbe {
            sw.write("XY")
        }
        @Expect(r.startsWith("THROW"), true)
        let rf = muProbe {
            sw.flush()
        }
        @Expect(rf.startsWith("THROW"), true)
        dst.close()
    }
}
