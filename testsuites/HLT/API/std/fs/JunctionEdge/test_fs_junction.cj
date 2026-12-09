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

import std.fs.*
import std.process.*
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

func probeStr(body: () -> String): String {
    try {
        return "NO-THROW ${body()}"
    } catch (e: Exception) {
        return "THROW ${e.toString()}"
    }
}

func mkJunction(link: String, target: String): String {
    let r = executeWithOutput("cmd", ["/c", "mklink", "/J", link, target],
        workingDirectory: None<Path>, environment: None<Map<String, String>>,
        stdIn: Inherit, stdOut: Pipe, stdErr: Pipe)
    let (code, _, _) = r
    return "${code}"
}

func makeScenario(name: String): (String, String) {
    let base = "./hlt_junc_${name}"
    let out = "./hlt_junc_${name}_out"
    let _ = removeIfExists(base, recursive: true)
    let _ = removeIfExists(out, recursive: true)
    Directory.create(base, recursive: true)
    Directory.create(out, recursive: true)
    let absBase = canonicalize(base).toString()
    let absOut = canonicalize(out).toString()
    File.writeTo("${absOut}/victim.txt", [1])
    Directory.create("${absBase}/tree")
    File.writeTo("${absBase}/tree/b.txt", [2])
    let mk = mkJunction("${absBase}\\tree\\esc", "${absOut}")
    return (absBase, "${mk}|${absOut}")
}

@Test
class TestFsJunction {
    @TestCase
    func junctionIdentityPins(): Unit {
        let base = "./hlt_junc_id"
        let out = "./hlt_junc_id_out"
        let _ = removeIfExists(base, recursive: true)
        let _ = removeIfExists(out, recursive: true)
        Directory.create("${out}", recursive: true)
        let absOut = canonicalize(out).toString()
        Directory.create(base)
        let mk = mkJunction("${canonicalize(base).toString()}\\esc", "${absOut}")
        let isSym = FileInfo("${base}/esc").isSymbolicLink()
        let isDir = FileInfo("${base}/esc").isDirectory()
        let through = exists("${base}/esc")
        let _ = probeUnit { => remove("${base}/esc") }
        let _ = remove(base, recursive: true)
        let _ = remove(out, recursive: true)
        @Expect(mk, "0")
        @Expect(isSym, true)
        @Expect(isDir, false)
        @Expect(through, true)
    }

    @TestCase
    func canonicalizeResolvesJunction(): Unit {
        let (absBase, info) = makeScenario("canon")
        let absOut = info.split("|")[1]
        let cj = probeStr { => canonicalize("${absBase}/tree/esc").toString() }
        let ct = canonicalize(absOut).toString()
        let _ = probeUnit { => remove("${absBase}/tree/esc") }
        let _ = remove(absBase, recursive: true)
        let _ = remove(absOut, recursive: true)
        @Expect(cj.contains("NO-THROW"), true)
        @Expect(cj.contains(ct), true)
    }

    @TestCase
    func removeJunctionLinkOnly(): Unit {
        let (absBase, info) = makeScenario("rmlink")
        let absOut = info.split("|")[1]
        let r = probeUnit { => remove("${absBase}/tree/esc") }
        let linkGone = !exists("${absBase}/tree/esc")
        let victimAlive = exists("${absOut}/victim.txt")
        let _ = remove(absBase, recursive: true)
        let _ = remove(absOut, recursive: true)
        @Expect(r, "NO-THROW")
        @Expect(linkGone, true)
        @Expect(victimAlive, true)
    }

    @TestCase
    func renameJunctionMovesLinkOnly(): Unit {
        let (absBase, info) = makeScenario("renj")
        let absOut = info.split("|")[1]
        let r = probeUnit { => rename("${absBase}/tree/esc", to: "${absBase}/tree/esc2") }
        let newLinkWorks = exists("${absBase}/tree/esc2/victim.txt")
        let victimAlive = exists("${absOut}/victim.txt")
        let _ = probeUnit { => remove("${absBase}/tree/esc2") }
        let _ = remove(absBase, recursive: true)
        let _ = remove(absOut, recursive: true)
        @Expect(r, "NO-THROW")
        @Expect(newLinkWorks, true)
        @Expect(victimAlive, true)
    }

    @TestCase
    func copyDirWithJunctionRefused(): Unit {
        let (absBase, info) = makeScenario("cpj")
        let absOut = info.split("|")[1]
        let r = probeUnit { => copy(Path(absBase), to: Path("${absBase}_copy"), overwrite: true) }
        let victimAlive = exists("${absOut}/victim.txt")
        let _ = probeUnit { => remove(absBase, recursive: true) }
        let _ = removeIfExists("${absBase}_copy", recursive: true)
        let _ = remove(absOut, recursive: true)
        @Expect(r.contains("FSException"), true)
        @Expect(victimAlive, true)
    }

    @TestCase
    func junctionLoopRemoveTerminates(): Unit {
        let base = "./hlt_junc_loop"
        let _ = removeIfExists(base, recursive: true)
        Directory.create(base, recursive: true)
        let absBase = canonicalize(base).toString()
        File.writeTo("${absBase}/data.txt", [1])
        let mk = mkJunction("${absBase}\\loop", "${absBase}")
        let r = probeUnit { => remove(absBase, recursive: true) }
        let _ = probeUnit { => remove("${base}/loop") }
        let _ = probeUnit { => remove(base, recursive: true) }
        @Expect(mk, "0")
        @Expect(r.contains("FSException"), true)
    }

    @TestCase
    func readFromJunctionRefused(): Unit {
        let base = "./hlt_junc_rf"
        let out = "./hlt_junc_rf_out"
        let _ = removeIfExists(base, recursive: true)
        let _ = removeIfExists(out, recursive: true)
        Directory.create("${out}", recursive: true)
        File.writeTo("${out}/t.txt", [1])
        Directory.create(base)
        let mk = mkJunction("${canonicalize(base).toString()}\\esc", "${canonicalize(out).toString()}")
        let rf = probeUnit { => Directory.readFrom("${base}/esc") }
        let through = exists("${base}/esc/t.txt")
        let _ = probeUnit { => remove("${base}/esc") }
        let _ = remove(base, recursive: true)
        let _ = remove(out, recursive: true)
        @Expect(mk, "0")
        @Expect(rf.contains("FSException"), true)
        @Expect(through, true)
    }

    @TestCase
    func renameOntoDirWithJunctionDoesNotEscape(): Unit {
        let base = "./hlt_junc_ren"
        let out = "./hlt_junc_ren_out"
        let _ = removeIfExists(base, recursive: true)
        let _ = removeIfExists(out, recursive: true)
        Directory.create("${out}", recursive: true)
        File.writeTo("${out}/external.txt", [9])
        Directory.create("${base}", recursive: true)
        Directory.create("${base}/victim")
        File.writeTo("${base}/victim/inner.txt", [1])
        let mk = mkJunction("${canonicalize(base).toString()}\\victim\\esc", "${canonicalize(out).toString()}")
        File.writeTo("${base}/src.txt", [3])
        let r = probeUnit { => rename("${base}/src.txt", to: "${base}/victim", overwrite: true) }
        let externalAlive = exists("${out}/external.txt")
        let _ = probeUnit { => remove("${base}/victim/esc") }
        let _ = probeUnit { => removeIfExists("${base}/victim", recursive: true) }
        let _ = remove(base, recursive: true)
        let _ = remove(out, recursive: true)
        @Expect(mk, "0")
        @Expect(r.contains("NO-THROW") || r.contains("FSException"), true)
        @Expect(externalAlive, true)
    }

    @TestCase
    func alternateDataStreamRoundtrip(): Unit {
        let dir = "./hlt_junc_ads"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        File.writeTo("${dir}/ads.txt", [5])
        let w = probeUnit { => File.writeTo("${dir}/ads.txt:secret", [83]) }
        let readSz = try { File.readFrom("${dir}/ads.txt:secret").size } catch (e: Exception) { -1 }
        let mainSz = FileInfo("${dir}/ads.txt").size
        let _ = remove(dir, recursive: true)
        @Expect(w, "NO-THROW")
        @Expect(readSz, 1)
        @Expect(mainSz, 1)
    }

    @TestCase
    func adsStreamRemoveKeepsMain(): Unit {
        let dir = "./hlt_junc_adsrm"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let abs = canonicalize(dir).toString()
        File.writeTo("${dir}/ads.txt", [1])
        let w = probeUnit { => File.writeTo("${dir}/ads.txt:secret", [83, 84]) }
        let r = probeUnit { => remove("${abs}/ads.txt:secret", recursive: false) }
        let mainAlive = exists("${abs}/ads.txt")
        let mainSz = try { File.readFrom("${abs}/ads.txt").size } catch (e: Exception) { -1 }
        let streamGone = probeUnit { => File.readFrom("${abs}/ads.txt:secret") }.contains("FSException")
        let _ = remove(dir, recursive: true)
        @Expect(w, "NO-THROW")
        @Expect(r, "NO-THROW")
        @Expect(mainAlive, true)
        @Expect(mainSz, 1)
        @Expect(streamGone, true)
    }

    @TestCase
    func adsOperationFacePins(): Unit {
        let dir = "./hlt_junc_adsop"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        let abs = canonicalize(dir).toString()
        File.writeTo("${dir}/f.txt", [1])
        File.writeTo("${dir}/f.txt:secret", [83, 84])
        let cp = probeUnit { => copy("${abs}/f.txt:secret", to: "${abs}/clone.txt", overwrite: true) }
        let main1 = exists("${abs}/f.txt")
        let rn = probeUnit { => rename("${abs}/f.txt:secret", to: "${abs}/f.txt:renamed", overwrite: true) }
        let main2 = try { File.readFrom("${abs}/f.txt").size } catch (e: Exception) { -1 }
        let ghost = exists("${abs}/f.txt:ghost")
        let _ = remove(dir, recursive: true)
        @Expect(cp.contains("FSException"), true)
        @Expect(main1, true)
        @Expect(rn.contains("FSException"), true)
        @Expect(main2, 1)
        @Expect(ghost, false)
    }

    @TestCase
    func trailingSlashOnFileRefused(): Unit {
        let dir = "./hlt_junc_slash"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        File.writeTo("${dir}/victim.txt", [4])
        let r = probeUnit { => remove("${dir}/victim.txt/") }
        let victimAlive = exists("${dir}/victim.txt")
        let _ = remove(dir, recursive: true)
        @Expect(r.contains("FSException"), true)
        @Expect(victimAlive, true)
    }

    @TestCase
    func caseInsensitiveFsRead(): Unit {
        let dir = "./hlt_junc_case"
        let _ = removeIfExists(dir, recursive: true)
        Directory.create(dir, recursive: true)
        File.writeTo("${dir}/Case.txt", [6])
        let sz = try { File.readFrom("${dir}/case.TXT").size } catch (e: Exception) { -1 }
        let _ = remove(dir, recursive: true)
        @Expect(sz, 1)
    }

    @TestCase
    func removeRecursiveDoesNotFollowJunctions(): Unit {
        let (absBase, info) = makeScenario("esc")
        let absOut = info.split("|")[1]
        let r = probeUnit { => remove(absBase, recursive: true) }
        let victimAlive = exists("${absOut}/victim.txt")
        let _ = probeUnit { => remove(absOut, recursive: true) }
        @Expect(r, "NO-THROW")
        @Expect(victimAlive, true)
    }

    @TestCase
    func removeJunctionLinkOnlyRecursive(): Unit {
        let base = "./hlt_junc_lkr"
        let out = "./hlt_junc_lkr_out"
        let _ = removeIfExists(base, recursive: true)
        let _ = removeIfExists(out, recursive: true)
        Directory.create("${out}/inner", recursive: true)
        File.writeTo("${out}/inner/victim.txt", [1])
        Directory.create(base, recursive: true)
        let absBase = canonicalize(base).toString()
        let absOut = canonicalize(out).toString()
        let mk = mkJunction("${absBase}\\lj", "${absOut}")

        let r = probeUnit { => remove("${absBase}/lj", recursive: true) }
        let linkGone = !exists("${absBase}/lj")
        let victimAlive = exists("${absOut}/inner/victim.txt")

        let mk2 = mkJunction("${absBase}\\lj2", "${absOut}")
        let ifRet = removeIfExists("${absBase}/lj2", recursive: true)
        let victimAlive2 = exists("${absOut}/inner/victim.txt")
        let _ = removeIfExists(base, recursive: true)
        let _ = removeIfExists(out, recursive: true)
        @Expect(mk, "0")
        @Expect(r, "NO-THROW")
        @Expect(linkGone, true)
        @Expect(victimAlive, true)
        @Expect(mk2, "0")
        @Expect(ifRet, true)
        @Expect(victimAlive2, true)
    }

    @TestCase
    func danglingJunctionCleanupNoZombie(): Unit {
        let base = "./hlt_junc_dg"
        let _ = removeIfExists(base, recursive: true)
        Directory.create("${base}/t", recursive: true)
        let absBase = canonicalize(base).toString()
        let mk = mkJunction("${absBase}\\dl", "${absBase}\\t")
        let _ = remove("${absBase}/t")
        let before = exists("${absBase}/dl")
        let rIf = probeUnit { => removeIfExists("${absBase}/dl", recursive: true) }
        let afterIf = exists("${absBase}/dl")
        let r2 = probeUnit { => remove("${absBase}/dl", recursive: true) }
        let after2 = exists("${absBase}/dl")
        let _ = removeIfExists(base, recursive: true)
        @Expect(mk, "0")
        @Expect(before, true)
        @Expect(rIf, "NO-THROW")
        @Expect(afterIf, false)
        @Expect(r2.contains("FSException"), true)
        @Expect(after2, false)
    }

    @TestCase
    func removeAncestorJunctionPathDoesNotFollow(): Unit {
        let base = "./hlt_junc_anc"
        let out = "./hlt_junc_anc_out"
        let _ = removeIfExists(base, recursive: true)
        let _ = removeIfExists(out, recursive: true)
        Directory.create("${out}/inner", recursive: true)
        File.writeTo("${out}/inner/victim.txt", [1])
        Directory.create("${base}/base", recursive: true)
        let absBase = canonicalize(base).toString()
        let absOut = canonicalize(out).toString()
        let mk = mkJunction("${absBase}\\base\\aj", "${absOut}")
        let r = probeUnit { => remove("${absBase}/base/aj/inner", recursive: true) }
        let victimAlive = exists("${absOut}/inner/victim.txt")
        let linkAlive = exists("${absBase}/base/aj")
        let _ = probeUnit { => let _ = executeWithOutput("cmd", ["/c", "rmdir", "${absBase}\\base\\aj"],
            workingDirectory: None<Path>, environment: None<Map<String, String>>,
            stdIn: Inherit, stdOut: Pipe, stdErr: Pipe) }
        let _ = removeIfExists(base, recursive: true)
        let _ = removeIfExists(out, recursive: true)
        @Expect(mk, "0")
        @Expect(r.contains("FSException"), true)
        @Expect(victimAlive, true)
        @Expect(linkAlive, true)
    }
}
