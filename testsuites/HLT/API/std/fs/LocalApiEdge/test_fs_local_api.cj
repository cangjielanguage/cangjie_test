/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 * 
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

// LEVEL: 1
// EXEC: %compiler %cmp_opt --experimental --enable-local-mode %f -o %output --mock=off %cmp_utest_opt
// RUN-EXEC: %run %run_opt %output %run_utest_opt %run_args 

import std.fs.*
import std.io.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

func probeUnit(body: () -> Unit): String {
    try {
        body()
        return "NO-THROW"
    } catch (e: Exception) {
        return "THROW ${e.toString()}"
    }
}

exclave func makeLocalPath(raw: String @local!): Path @local? {
    let p: Path @local? = Path(raw) @local!
    p
}

@Test
class TestFsLocalApi {
    @TestCase
    func localPathConstructAndProps(): Unit {
        removeIfExists("./hlt_local_scratch", recursive: true)
        Directory.create("./hlt_local_scratch/sub", recursive: true)
        let raw: String @local! = "./hlt_local_scratch/sub/y.txt"
        let p: Path @local! = Path(raw) @local!
        let parent: Path @local! = p.parent
        let parentStr = String(parent.toString())
        let p2q: Path @local? = p
        let fn = String(p2q.fileName)
        let abs = p2q.isAbsolute()
        removeIfExists("./hlt_local_scratch", recursive: true)
        @Expect(parentStr, "./hlt_local_scratch/sub")
        @Expect(fn, "y.txt")
        @Expect(abs, false)
    }

    @TestCase
    func localCanonicalize(): Unit {
        removeIfExists("./hlt_local_scratch", recursive: true)
        Directory.create("./hlt_local_scratch", recursive: true)
        let raw: String @local! = "./hlt_local_scratch/a.txt"
        File.writeTo("./hlt_local_scratch/a.txt", [1])
        let c = canonicalize(raw)
        let cs = String(c.toString())
        removeIfExists("./hlt_local_scratch", recursive: true)
        @Expect(cs.contains("hlt_local_scratch"), true)
        @Expect(cs.contains("\\"), true)
    }

    @TestCase
    func localFileInfo(): Unit {
        removeIfExists("./hlt_local_scratch", recursive: true)
        Directory.create("./hlt_local_scratch", recursive: true)
        File.writeTo("./hlt_local_scratch/a.txt", [1, 2, 3])
        let raw: String @local! = "./hlt_local_scratch/a.txt"
        let p: Path @local! = Path(raw) @local!
        let info: FileInfo @local! = FileInfo(p) @local!
        let infoQ: FileInfo @local? = info
        let sz = infoQ.size
        let nm = String(infoQ.name)
        removeIfExists("./hlt_local_scratch", recursive: true)
        @Expect(sz, 3)
        @Expect(nm, "a.txt")
    }

    @TestCase
    func localJoin(): Unit {
        let baseRaw: String @local! = "./hlt_local_scratch"
        let base: Path @local! = Path(baseRaw) @local!
        let partRaw: String @local! = "sub/x.txt"
        let joined: Path @local! = base.join(partRaw)
        let js = String(joined.toString())
        @Expect(js.contains("hlt_local_scratch"), true)
        @Expect(js.contains("sub"), true)
    }

    @TestCase
    func localFileDescriptorAndRead(): Unit {
        removeIfExists("./hlt_local_scratch", recursive: true)
        Directory.create("./hlt_local_scratch", recursive: true)
        File.writeTo("./hlt_local_scratch/f.txt", [70, 71])
        let fnormal = File("./hlt_local_scratch/f.txt", OpenMode.Read)
        let fd: FileDescriptor @local? = fnormal.fileDescriptor
        let h1 = fd.fileHandle
        let h2 = fd.fileHandle
        let raw: String @local! = "./hlt_local_scratch/f.txt"
        let fr: File @local! = File(raw, OpenMode.Read) @local!
        let buf: Array<Byte> @local! = Array<Byte>(2, repeat: 0) @local!
        let n = fr.read(buf)
        let b0 = buf[0]
        fr.close()
        fnormal.close()
        removeIfExists("./hlt_local_scratch", recursive: true)
        @Expect(h1, h2)
        @Expect(n, 2)
        @Expect(b0, 70)
    }

    @TestCase
    func localFileWriteRoundTrip(): Unit {
        removeIfExists("./hlt_local_scratch", recursive: true)
        Directory.create("./hlt_local_scratch", recursive: true)
        let raw: String @local! = "./hlt_local_scratch/f.txt"
        let fw: File @local! = File(raw, OpenMode.ReadWrite) @local!
        let buf: Array<Byte> @local! = Array<Byte>(2, repeat: 70) @local!
        let r = try {
            fw.write(buf)
            "NO-THROW"
        } catch (e: Exception) {
            "THROW ${e.toString()}"
        }
        fw.close()
        var ok = false
        if (r == "NO-THROW") {
            ok = try { File.readFrom("./hlt_local_scratch/f.txt") == [70, 70] } catch (e: Exception) { false }
        }
        removeIfExists("./hlt_local_scratch", recursive: true)
        @Expect(r, "NO-THROW")
        @Expect(ok, true)
    }
}
