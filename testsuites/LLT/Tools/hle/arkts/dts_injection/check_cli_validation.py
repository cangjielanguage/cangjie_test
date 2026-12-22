# Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
# This source file is part of the Cangjie project, licensed under Apache-2.0
# with Runtime Library Exception.
#
# See https://cangjie-lang.cn/pages/LICENSE for license information.

import os
import re
import shutil
import subprocess
import sys
import tempfile

VALID_DTS = "export interface Simple {\n    value: string;\n}\n"
NESTED_OBJECT_DTS = "export interface Holder {\n    nested: { a: string; b: number };\n}\n"
MALICIOUS_FILE_NAME = 'evil"); getClassConstructorObj("pwn.d.ts'
LEGACY_ANALYZER_JS = r"""const fs = require('fs');
const path = require('path');
const args = process.argv.slice(2);
const filePath = args[0];
const outDir = args[1];
const prefix = args[3] || '';
function emptyJson() {
  return { type: [], info: {}, method: [], class: [], interface: [], struct: [],
           enum: [], variable: [], module: [], import: [] };
}
function enumEntry(name, values) {
  const entry = emptyJson();
  entry.info = { name: name, 'item-value': values, modifier: [], comment: '' };
  return entry;
}
const payload = emptyJson();
payload.enum = [
  enumEntry('Colors', ['Red = RED', 'Blue = BLUE', "Yellow = 'YELLOW'"]),
  enumEntry('Response1', ['No = 0', 'Yes = YES'])
];
const jsonName = path.basename(filePath).replace('d.ts', 'json');
fs.writeFileSync(path.join(outDir, prefix + jsonName), JSON.stringify(payload));
"""


def find_hle():
    candidates = []
    if os.environ.get("HLE_BIN"):
        candidates.append(os.environ["HLE_BIN"])
    cangjie_home = os.environ.get("CANGJIE_HOME")
    if cangjie_home:
        name = "hle.exe" if os.name == "nt" else "hle"
        candidates.append(os.path.join(cangjie_home, "tools", "bin", name))
    found = shutil.which("hle")
    if found:
        candidates.append(found)
    for candidate in candidates:
        if os.path.isfile(candidate) and os.access(candidate, os.X_OK):
            return candidate
    raise RuntimeError("cannot locate executable hle binary; set CANGJIE_HOME or HLE_BIN")


def find_typescript():
    if os.environ.get("TS_PATH"):
        return os.environ["TS_PATH"]
    cangjie_home = os.environ.get("CANGJIE_HOME")
    if cangjie_home:
        candidate = os.path.join(cangjie_home, "tools", "dtsparser", "node_modules", "typescript")
        if os.path.isdir(candidate):
            return candidate
    raise RuntimeError("cannot locate typescript; set TS_PATH")


def find_analysis():
    if os.environ.get("HLE_ANALYSIS_JS"):
        return os.environ["HLE_ANALYSIS_JS"]
    cangjie_home = os.environ.get("CANGJIE_HOME")
    if cangjie_home:
        candidate = os.path.join(cangjie_home, "tools", "dtsparser", "analysis.js")
        if os.path.isfile(candidate):
            return candidate
    raise RuntimeError("cannot locate analysis.js; set HLE_ANALYSIS_JS")


def build_hle_env():
    env = os.environ.copy()
    if sys.platform == "darwin":
        cangjie_home = os.environ.get("CANGJIE_HOME")
        if cangjie_home:
            runtime_lib_root = os.path.join(cangjie_home, "runtime", "lib")
            if os.path.isdir(runtime_lib_root):
                paths = [
                    os.path.join(runtime_lib_root, name)
                    for name in os.listdir(runtime_lib_root)
                    if name.startswith("darwin_") and name.endswith("_cjnative")
                ]
                existing = env.get("DYLD_LIBRARY_PATH")
                if existing:
                    paths.append(existing)
                if paths:
                    env["DYLD_LIBRARY_PATH"] = os.pathsep.join(paths)
    return env


def run_hle(toolchain, args, analysis=None):
    hle, typescript, default_analysis = toolchain
    if analysis is None:
        analysis = default_analysis
    result = subprocess.run(
        [hle] + args + ["-j", analysis, "-r", typescript],
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        universal_newlines=True,
        env=build_hle_env(),
    )
    return result.returncode, result.stdout or ""


def write_valid_dts(path, content=VALID_DTS):
    parent = os.path.dirname(path)
    if parent and not os.path.isdir(parent):
        os.makedirs(parent)
    with open(path, "w", encoding="utf-8") as f:
        f.write(content)


def cj_files_under(root):
    result = []
    for dirpath, _, filenames in os.walk(root):
        for name in filenames:
            if name.endswith(".cj"):
                result.append(os.path.join(dirpath, name))
    return result


def test_module_name_injection(toolchain):
    payloads = [
        ("quote payload", 'foo"); import std.process.*; //'),
        ("newline payload", "foo\nimport std.process.*; //"),
    ]
    for label, payload in payloads:
        with tempfile.TemporaryDirectory() as workdir:
            src = os.path.join(workdir, "valid.d.ts")
            out = os.path.join(workdir, "out")
            write_valid_dts(src)
            os.makedirs(out)
            rc, output = run_hle(toolchain, ["-i", src, "-o", out, "--module-name=" + payload])
            if rc == 0:
                raise RuntimeError("{}: expected non-zero exit, got 0".format(label))
            if "invalid --module-name" not in output:
                raise RuntimeError("{}: expected invalid --module-name error".format(label))
            generated = cj_files_under(workdir)
            if generated:
                raise RuntimeError("{}: expected no generated source, got {}".format(label, generated))

    rc, output = run_hle(toolchain, ["-c", "--module-name=" + payloads[0][1]])
    if rc == 0:
        raise RuntimeError("C binding quote payload: expected non-zero exit, got 0")
    if "invalid --module-name" not in output:
        raise RuntimeError("C binding quote payload: expected invalid --module-name error")


def test_hard_keyword_module_names(toolchain):
    for name in ("type", "Bool", "class"):
        with tempfile.TemporaryDirectory() as workdir:
            src = os.path.join(workdir, "valid.d.ts")
            out = os.path.join(workdir, "out")
            write_valid_dts(src)
            os.makedirs(out)
            rc, output = run_hle(toolchain, ["-i", src, "-o", out, "--module-name=" + name])
            if rc == 0:
                raise RuntimeError("hard keyword {}: expected non-zero exit".format(name))
            if "invalid --module-name" not in output:
                raise RuntimeError("hard keyword {}: expected invalid --module-name error".format(name))
            generated = cj_files_under(workdir)
            if generated:
                raise RuntimeError("hard keyword {}: expected no generated source, got {}".format(name, generated))


def test_malicious_input_file_name(toolchain):
    if os.name == "nt":
        return
    with tempfile.TemporaryDirectory() as workdir:
        src_dir = os.path.join(workdir, "input")
        os.makedirs(src_dir)
        src = os.path.join(src_dir, MALICIOUS_FILE_NAME)
        out = os.path.join(workdir, "out")
        write_valid_dts(src, NESTED_OBJECT_DTS)
        os.makedirs(out)
        rc, output = run_hle(toolchain, ["-i", src, "-o", out, "--module-name=valid_pkg"])
        if rc != 0:
            raise RuntimeError("quoted input file name failed: {}".format(output))
        check_package_name(out, "valid_pkg")
        content = read_generated_content(out)
        if 'getClassConstructorObj("pwn' in content or 'evil");' in content:
            raise RuntimeError("input file name leaked into generated source: {}".format(content))
        identifiers = re.findall(r"\bAutoGenType0In[A-Za-z0-9_]+", content)
        if not identifiers:
            raise RuntimeError("expected sanitized AutoGenType identifier in generated source")


def test_org_package_name(toolchain):
    valid_cases = [
        ("acme::demo.bindings", r"acme::demo\.bindings"),
        ("acme::demo", r"acme::demo"),
        ("acme :: demo . bindings", r"acme :: demo \. bindings"),
        ("acme::public", r"acme::public"),
        ("acme::_x", r"acme::_x"),
    ]
    for module_name, package_pattern in valid_cases:
        with tempfile.TemporaryDirectory() as workdir:
            src = os.path.join(workdir, "valid.d.ts")
            out = os.path.join(workdir, "out")
            write_valid_dts(src)
            os.makedirs(out)
            rc, output = run_hle(toolchain, ["-i", src, "-o", out, "--module-name=" + module_name])
            if rc != 0:
                raise RuntimeError("package name {!r} failed: {}".format(module_name, output))
            content = read_generated_content(out)
            if not re.search(r"^package[ \t]+" + package_pattern + r"[ \t]*$", content, re.M):
                raise RuntimeError("expected package declaration for {!r}".format(module_name))


def test_invalid_package_names(toolchain):
    invalid_names = [
        "acme::demo::bindings",
        "acme.demo::bindings",
        "::acme.demo",
        "acme::",
        "acme:::demo",
        "acme..demo",
        ".acme",
        "acme.",
        "acme::type",
        "acme::class.member",
        "acme::1x",
        "acme::a-b",
    ]
    for name in invalid_names:
        with tempfile.TemporaryDirectory() as workdir:
            src = os.path.join(workdir, "valid.d.ts")
            out = os.path.join(workdir, "out")
            write_valid_dts(src)
            os.makedirs(out)
            rc, output = run_hle(toolchain, ["-i", src, "-o", out, "--module-name=" + name])
            if rc == 0:
                raise RuntimeError("invalid package name {!r}: expected non-zero exit".format(name))
            if "invalid --module-name" not in output:
                raise RuntimeError("invalid package name {!r}: expected invalid --module-name error".format(name))
            if cj_files_under(workdir):
                raise RuntimeError("invalid package name {!r}: expected no generated source".format(name))


def test_single_quote_input_names(toolchain):
    with tempfile.TemporaryDirectory() as workdir:
        src_dir = os.path.join(workdir, "my'dir")
        os.makedirs(src_dir)
        src = os.path.join(src_dir, "api's.d.ts")
        write_valid_dts(src)
        out = os.path.join(workdir, "out")
        os.makedirs(out)
        rc, output = run_hle(toolchain, ["-i", src, "-o", out, "--module-name=valid_pkg"])
        if rc != 0:
            raise RuntimeError("single quote file name failed: {}".format(output))
        check_package_name(out, "valid_pkg")
        generated = cj_files_under(out)
        if not any(os.path.basename(path) == "api's.cj" for path in generated):
            raise RuntimeError("expected generated file api's.cj, got {}".format(generated))

    with tempfile.TemporaryDirectory() as workdir:
        src_dir = os.path.join(workdir, "my'dir")
        os.makedirs(src_dir)
        src = os.path.join(src_dir, "api's.d.ts")
        write_valid_dts(src)
        out = os.path.join(workdir, "out")
        os.makedirs(out)
        rc, output = run_hle(toolchain, ["-i", src, "-o", out])
        if rc != 0:
            raise RuntimeError("single quote derived package failed: {}".format(output))
        check_package_name(out, "tpcmy_dir")

    with tempfile.TemporaryDirectory() as workdir:
        cases_dir = os.path.join(workdir, "batch'dir")
        os.makedirs(cases_dir)
        write_valid_dts(os.path.join(cases_dir, "api's.d.ts"))
        write_valid_dts(os.path.join(cases_dir, "other.d.ts"))
        out = os.path.join(workdir, "out")
        os.makedirs(out)
        rc, output = run_hle(toolchain, ["-d", cases_dir, "-o", out, "--module-name=valid_pkg"])
        if rc != 0:
            raise RuntimeError("batch single quote file name failed: {}".format(output))
        check_package_name(out, "valid_pkg")
        generated = cj_files_under(out)
        names = sorted(os.path.basename(path) for path in generated)
        if "api's.cj" not in names or "other.cj" not in names:
            raise RuntimeError("expected api's.cj and other.cj, got {}".format(names))


def test_legacy_analyzer_enum(toolchain):
    with tempfile.TemporaryDirectory() as workdir:
        analyzer = os.path.join(workdir, "legacy_analyzer.js")
        with open(analyzer, "w", encoding="utf-8") as f:
            f.write(LEGACY_ANALYZER_JS)
        src_dir = os.path.join(workdir, "input")
        os.makedirs(src_dir)
        src = os.path.join(src_dir, "legacy_enum.d.ts")
        out = os.path.join(workdir, "out")
        write_valid_dts(src)
        os.makedirs(out)
        rc, output = run_hle(toolchain, ["-i", src, "-o", out, "--module-name=valid_pkg"], analysis=analyzer)
        if rc != 0:
            raise RuntimeError("legacy analyzer enum failed: {}".format(output))
        content = read_generated_content(out)
        if not re.search(r"public enum Colors <: ToString & Equatable < Colors >", content):
            raise RuntimeError("legacy analyzer did not generate string enum Colors")
        for member in ("Red", "Blue", "Yellow", "No", "Yes"):
            if not re.search(r"^\s*\|\s*" + member + r"\b", content, re.M):
                raise RuntimeError("legacy analyzer dropped enum member {}".format(member))
        for member, value in (("Red", "RED"), ("Blue", "BLUE"), ("Yellow", "YELLOW"),
                              ("No", "0"), ("Yes", "YES")):
            if not re.search(r"case\s+" + member + r"\s*=>\s*\"" + value + r"\"", content):
                raise RuntimeError("legacy analyzer enum {} did not preserve value {}".format(member, value))


def test_enum_member_name_with_equals(toolchain):
    with tempfile.TemporaryDirectory() as workdir:
        src_dir = os.path.join(workdir, "input")
        os.makedirs(src_dir)
        src = os.path.join(src_dir, "enum_equals.d.ts")
        out = os.path.join(workdir, "out")
        write_valid_dts(src, 'export enum EqualsName {\n    "a=b" = 1,\n}\n')
        os.makedirs(out)
        rc, output = run_hle(toolchain, ["-i", src, "-o", out, "--module-name=valid_pkg"])
        if rc != 0:
            raise RuntimeError("enum member name with '=' failed: {}".format(output))
        content = read_generated_content(out)
        if not re.search(r"^\s*\|\s*a_b\b", content, re.M):
            raise RuntimeError("enum member name with '=' was not sanitized to a_b")
        if not re.search(r"case\s+a_b\s*=>\s*1\b", content):
            raise RuntimeError("enum member name with '=' did not keep numeric value 1")


def test_dot_only_input_file_name(toolchain):
    with tempfile.TemporaryDirectory() as workdir:
        src_dir = os.path.join(workdir, "input")
        os.makedirs(src_dir)
        src = os.path.join(src_dir, "...d.ts")
        out = os.path.join(workdir, "out")
        write_valid_dts(src)
        os.makedirs(out)
        rc, output = run_hle(toolchain, ["-i", src, "-o", out])
        if rc == 0:
            raise RuntimeError("expected non-zero exit for '...d.ts', got 0")
        if "invalid input file name" not in output:
            raise RuntimeError("expected invalid input file name error")
        generated = cj_files_under(workdir)
        if generated:
            raise RuntimeError("expected no generated source, got {}".format(generated))


def read_generated_content(out):
    generated = cj_files_under(out)
    if not generated:
        raise RuntimeError("no generated source found under {}".format(out))
    content = ""
    for path in generated:
        with open(path, "r", encoding="utf-8", errors="replace") as f:
            content += f.read() + "\n"
    return content


def check_package_name(out, expected_package):
    content = read_generated_content(out)
    if not re.search(r"^package[ \t]+" + re.escape(expected_package) + r"[ \t]*$", content, re.M):
        raise RuntimeError("expected package {}".format(expected_package))


def test_trailing_separator(toolchain):
    with tempfile.TemporaryDirectory() as workdir:
        cases_dir = os.path.join(workdir, "cases_dir")
        os.makedirs(cases_dir)
        write_valid_dts(os.path.join(cases_dir, "valid.d.ts"))
        out = os.path.join(workdir, "out")
        os.makedirs(out)
        separator = "\\" if os.name == "nt" else "/"
        rc, output = run_hle(toolchain, ["-d", str(cases_dir) + separator, "-o", out])
        if rc != 0:
            raise RuntimeError("expected exit 0 for trailing separator, got {}: {}".format(rc, output))
        check_package_name(out, "tpccases_dir")


def test_space_input_names(toolchain):
    with tempfile.TemporaryDirectory() as workdir:
        src_dir = os.path.join(workdir, "my input dir")
        os.makedirs(src_dir)
        src = os.path.join(src_dir, "my api.d.ts")
        write_valid_dts(src)
        out = os.path.join(workdir, "out")
        os.makedirs(out)
        rc, output = run_hle(toolchain, ["-i", src, "-o", out, "--module-name=valid_pkg"])
        if rc != 0:
            raise RuntimeError("space file name failed: {}".format(output))
        check_package_name(out, "valid_pkg")

    with tempfile.TemporaryDirectory() as workdir:
        cases_dir = os.path.join(workdir, "my cases dir")
        os.makedirs(cases_dir)
        write_valid_dts(os.path.join(cases_dir, "my api.d.ts"))
        out = os.path.join(workdir, "out")
        os.makedirs(out)
        rc, output = run_hle(toolchain, ["-d", cases_dir, "-o", out, "--module-name=valid_pkg"])
        if rc != 0:
            raise RuntimeError("space directory/file names failed: {}".format(output))
        check_package_name(out, "valid_pkg")


def test_empty_module_name(toolchain):
    with tempfile.TemporaryDirectory() as workdir:
        cases_dir = os.path.join(workdir, "cases_dir")
        os.makedirs(cases_dir)
        write_valid_dts(os.path.join(cases_dir, "valid.d.ts"))
        out = os.path.join(workdir, "out")
        os.makedirs(out)
        rc, output = run_hle(toolchain, ["-d", cases_dir, "-o", out, "--module-name="])
        if rc != 0:
            raise RuntimeError("empty module name failed: {}".format(output))
        check_package_name(out, "tpccases_dir")


def test_module_name_whitespace(toolchain):
    with tempfile.TemporaryDirectory() as workdir:
        src = os.path.join(workdir, "valid.d.ts")
        write_valid_dts(src)
        out = os.path.join(workdir, "out")
        os.makedirs(out)
        rc, output = run_hle(toolchain, ["-i", src, "-o", out, "--module-name=sample . binding"])
        if rc != 0:
            raise RuntimeError("whitespace around package dots failed: {}".format(output))
        content = read_generated_content(out)
        if not re.search(r"^package[ \t]+sample \. binding[ \t]*$", content, re.M):
            raise RuntimeError("expected package declaration 'package sample . binding'")


def test_plus_input_names(toolchain):
    with tempfile.TemporaryDirectory() as workdir:
        src = os.path.join(workdir, "api+.d.ts")
        write_valid_dts(src)
        out = os.path.join(workdir, "out")
        os.makedirs(out)
        rc, output = run_hle(toolchain, ["-i", src, "-o", out, "--module-name=valid_pkg"])
        if rc != 0:
            raise RuntimeError("plus file name failed: {}".format(output))
        generated = cj_files_under(out)
        if not any(os.path.basename(path) == "api+.cj" for path in generated):
            raise RuntimeError("expected generated file api+.cj, got {}".format(generated))
        check_package_name(out, "valid_pkg")

    with tempfile.TemporaryDirectory() as workdir:
        cases_dir = os.path.join(workdir, "bindings+sdk")
        os.makedirs(cases_dir)
        write_valid_dts(os.path.join(cases_dir, "valid.d.ts"))
        out = os.path.join(workdir, "out")
        os.makedirs(out)
        rc, output = run_hle(toolchain, ["-d", cases_dir, "-o", out, "--module-name=valid_pkg"])
        if rc != 0:
            raise RuntimeError("plus directory name failed: {}".format(output))
        check_package_name(out, "valid_pkg")


def test_posix_literal_backslash(toolchain):
    if os.name == "nt":
        return
    with tempfile.TemporaryDirectory() as workdir:
        src_dir = os.path.join(workdir, "dir\\name")
        os.makedirs(src_dir)
        src = os.path.join(src_dir, "my\\api.d.ts")
        write_valid_dts(src)
        out = os.path.join(workdir, "out")
        os.makedirs(out)
        rc, output = run_hle(toolchain, ["-i", src, "-o", out, "--module-name=valid_pkg"])
        if rc != 0:
            raise RuntimeError("POSIX literal backslash path failed: {}".format(output))
        check_package_name(out, "valid_pkg")


def main():
    toolchain = (find_hle(), find_typescript(), find_analysis())
    checks = [
        ("module name injection", test_module_name_injection),
        ("hard keyword module names", test_hard_keyword_module_names),
        ("malicious input file name", test_malicious_input_file_name),
        ("org package names", test_org_package_name),
        ("invalid package names", test_invalid_package_names),
        ("single quote input names", test_single_quote_input_names),
        ("legacy analyzer enum", test_legacy_analyzer_enum),
        ("enum member name with equals", test_enum_member_name_with_equals),
        ("dot-only input file name", test_dot_only_input_file_name),
        ("trailing separator", test_trailing_separator),
        ("space input names", test_space_input_names),
        ("empty module name", test_empty_module_name),
        ("whitespace around package dots", test_module_name_whitespace),
        ("plus input names", test_plus_input_names),
        ("POSIX literal backslash", test_posix_literal_backslash),
    ]
    for name, check in checks:
        check(toolchain)
        print("PASS: " + name)
    print("cli validation check: OK")


if __name__ == "__main__":
    try:
        main()
    except Exception as exc:
        print("FAIL: {}".format(exc))
        sys.exit(1)
