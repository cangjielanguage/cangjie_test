# Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
# This source file is part of the Cangjie project, licensed under Apache-2.0
# with Runtime Library Exception.
#
# See https://cangjie-lang.cn/pages/LICENSE for license information.

import json
import os
import re
import shutil
import subprocess
import sys
import tempfile

INJECTION_STEM = "a { } public let audit_marker = 1; enum B"
EXPECTED_ENUM = "AutoGenType0Ina_____public_let_audit_marker___1__enum_B"

# Issue #981 / PR #1474 review residual: with --lib and no --module-name the
# package name is derived from the parent directory plus the .d.ts file name.
# A semicolon payload in the file name must not break out of the package
# declaration, and an ordinary hyphen must still yield a legal package name.
MALICIOUS_PACKAGE_STEM = "a; public let audit_marker = 1; let b=1"
HYPHEN_PACKAGE_STEM = "my-file"

UNION_JSON = {
    "info": {},
    "type": [],
    "variable": [],
    "enum": [],
    "class": [],
    "interface": [{
        "info": {"name": "Holder", "modifier": ["export"], "father": [], "typeParameters": [], "comment": ""},
        "variable": [{
            "info": {
                "name": "u", "value": "", "type": "string | number", "modifier": [],
                "comment": "", "isOptional": False, "typeNode": "(union (string) (number))"
            }
        }],
        "method": []
    }],
    "method": [],
    "import": [],
    "symbols": {},
    "module": []
}

ANONYMOUS_OBJECT_JSON = {
    "info": {},
    "type": [],
    "variable": [],
    "enum": [],
    "class": [],
    "struct": [],
    "interface": [{
        "info": {"name": "Holder", "modifier": ["export"], "father": [], "typeParameters": [], "comment": ""},
        "variable": [{
            "info": {
                "name": "nested", "value": "", "type": "{ a: String; b: number }", "modifier": [],
                "comment": "", "isOptional": False,
                "typeNode": "(literal (prop a (string)) (prop b (number)))"
            }
        }],
        "method": []
    }],
    "method": [],
    "import": [],
    "symbols": {},
    "module": []
}

STATIC_CLASS_JSON = {
    "info": {},
    "type": [],
    "variable": [],
    "enum": [],
    "interface": [],
    "struct": [],
    "class": [{
        "info": {"name": "Sample", "modifier": ["ExportKeyword"], "father": [], "typeParameters": [], "comment": ""},
        "type": [],
        "variable": [{
            "info": {
                "name": "instance", "value": "", "type": "Sample", "modifier": ["StaticKeyword"],
                "isOptional": False, "typeNode": "(ref Sample)", "inferredType": "(ref Sample)", "comment": ""
            }
        }],
        "method": [{
            "info": {
                "name": "make", "param": [], "return": "Sample", "modifier": ["StaticKeyword"],
                "isConstructor": False, "parameters": [], "returnTypeNode": "(ref Sample)",
                "typeParameters": [], "comment": ""
            }
        }],
        "class": [],
        "interface": [],
        "struct": [],
        "enum": [],
        "module": [],
        "import": []
    }],
    "method": [],
    "import": [],
    "symbols": {},
    "module": []
}


def sanitize_identifier_part(value):
    sanitized = re.sub(r"[^\w]", "_", value, flags=re.UNICODE)
    return sanitized if sanitized else "_"


def find_hle():
    candidates = []
    env_hle = os.environ.get("HLE_BIN")
    if env_hle:
        candidates.append(env_hle)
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


def write_json(path, data):
    parent = os.path.dirname(path)
    if parent and not os.path.isdir(parent):
        os.makedirs(parent)
    with open(path, "w", encoding="utf-8") as f:
        json.dump(data, f)


def write_dts(path):
    parent = os.path.dirname(path)
    if parent and not os.path.isdir(parent):
        os.makedirs(parent)
    with open(path, "w", encoding="utf-8") as f:
        f.write("export interface Holder {\n    u: string | number;\n}\n")


def json_name_for(ark_file_name):
    if ark_file_name.endswith(".d.ts"):
        return ark_file_name.replace("d.ts", "json")
    return ark_file_name.replace("d.ets", "json")


def run_hle(hle, args):
    result = subprocess.run(
        [hle] + args,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        universal_newlines=True,
        env=build_hle_env(),
    )
    if result.returncode != 0:
        raise RuntimeError("hle failed (rc={}):\n{}".format(result.returncode, result.stdout))


def collect_cj(root):
    contents = []
    for dirpath, _, filenames in os.walk(root):
        for name in filenames:
            if name.endswith(".cj"):
                path = os.path.join(dirpath, name)
                if os.path.basename(path) in (
                    "ark_api_call_async.cj", "business_exception.cj", "callback_manager.cj"
                ):
                    continue
                with open(path, "r", encoding="utf-8", errors="replace") as f:
                    contents.append((path, f.read()))
    if not contents:
        raise RuntimeError("no generated .cj file found under {}".format(root))
    return contents


def verify_sanitized(contents, expected_identifier, expect_enum=True):
    content = "\n".join(text for _, text in contents)
    kind = "enum" if expect_enum else "open class"
    if not re.search(r"\bpublic " + kind + " " + re.escape(expected_identifier) + r"\b", content):
        raise RuntimeError("expected sanitized identifier {} was not generated".format(expected_identifier))
    if "audit_marker = 1" in content or re.search(r"\bpublic let audit_marker\b", content):
        raise RuntimeError("injected declaration found in generated code")
    names = re.findall(r"AutoGenType\d+In\w*", content, flags=re.UNICODE)
    if not names:
        raise RuntimeError("no AutoGenType identifier found in generated code")
    for name in names:
        if not re.fullmatch(r"AutoGenType\d+In\w*", name, flags=re.UNICODE):
            raise RuntimeError("unsanitized AutoGenType identifier: {}".format(name))
    return content


def run_single_case(hle, stem, ext, fixture_json, expected_identifier, expect_enum=True):
    with tempfile.TemporaryDirectory() as workdir:
        input_dir = os.path.join(workdir, "in")
        output_dir = os.path.join(workdir, "out")
        json_dir = os.path.join(output_dir, "json", "arkts")
        os.makedirs(input_dir)
        os.makedirs(json_dir)

        ark_file_name = stem + ext
        dts_path = os.path.join(input_dir, ark_file_name)
        write_dts(dts_path)
        write_json(os.path.join(json_dir, json_name_for(ark_file_name)), fixture_json)

        # A no-op analyzer script skips node parsing and makes hle consume the
        # pre-generated JSON above, so the test does not depend on TypeScript.
        noop_js = os.path.join(workdir, "noop.js")
        with open(noop_js, "w", encoding="utf-8") as f:
            f.write("")

        run_hle(hle, ["-i", dts_path, "-o", output_dir, "-j", noop_js, "--module-name=safe_pkg"])
        contents = collect_cj(os.path.join(output_dir, "cj"))
        return verify_sanitized(contents, expected_identifier, expect_enum)


def test_union_injection(hle):
    content = run_single_case(hle, INJECTION_STEM, ".d.ts", UNION_JSON, EXPECTED_ENUM)
    return content


def test_anonymous_object_injection(hle):
    expected = "AutoGenType0In" + sanitize_identifier_part(INJECTION_STEM)
    run_single_case(hle, INJECTION_STEM, ".d.ts", ANONYMOUS_OBJECT_JSON, expected, expect_enum=False)


def test_dets_extension(hle):
    stem = "dets { } public let audit_marker = 1; enum B"
    expected = "AutoGenType0In" + sanitize_identifier_part(stem)
    run_single_case(hle, stem, ".d.ets", UNION_JSON, expected)


def test_empty_and_invalid_stems(hle):
    run_single_case(hle, "", ".d.ts", UNION_JSON, "AutoGenType0In_")
    run_single_case(hle, "@@", ".d.ts", UNION_JSON, "AutoGenType0In__")


def test_directory_prefix_injection(hle):
    with tempfile.TemporaryDirectory() as workdir:
        input_root = os.path.join(workdir, "in_root")
        sub_dir = "sub { } dir"
        ark_file_name = "a b.d.ts"
        dts_path = os.path.join(input_root, sub_dir, ark_file_name)
        write_dts(dts_path)

        output_dir = os.path.join(workdir, "out")
        prefix = sub_dir.replace("/", "_") + "_"
        json_dir = os.path.join(output_dir, "json", "arkts")
        write_json(os.path.join(json_dir, prefix + json_name_for(ark_file_name)), UNION_JSON)

        noop_js = os.path.join(workdir, "noop.js")
        with open(noop_js, "w", encoding="utf-8") as f:
            f.write("")

        run_hle(hle, ["-d", input_root, "-o", output_dir, "-j", noop_js, "--module-name=safe_pkg"])
        contents = collect_cj(os.path.join(output_dir, "cj"))
        expected = "AutoGenType0In" + sanitize_identifier_part(prefix + ark_file_name[:-len(".d.ts")])
        verify_sanitized(contents, expected)


def test_non_ascii_filename(hle):
    stem = "中文{ }public let audit_marker = 1; enum B"
    expected = "AutoGenType0In" + sanitize_identifier_part(stem)
    run_single_case(hle, stem, ".d.ts", UNION_JSON, expected)


def test_posix_boundary_filename(hle):
    if os.name == "nt":
        return
    stem = 'q"uote_中文{ }'
    expected = "AutoGenType0In" + sanitize_identifier_part(stem)
    run_single_case(hle, stem, ".d.ts", UNION_JSON, expected)


def test_unicode_filenames_stay_distinct(hle):
    with tempfile.TemporaryDirectory() as workdir:
        input_dir = os.path.join(workdir, "in")
        output_dir = os.path.join(workdir, "out")
        json_dir = os.path.join(output_dir, "json", "arkts")
        os.makedirs(input_dir)
        os.makedirs(json_dir)

        for stem, interface_name in (("订单", "OrderHolder"), ("库存", "StockHolder")):
            write_dts(os.path.join(input_dir, stem + ".d.ts"))
            fixture = json.loads(json.dumps(UNION_JSON))
            fixture["interface"][0]["info"]["name"] = interface_name
            write_json(os.path.join(json_dir, json_name_for(stem + ".d.ts")), fixture)

        noop_js = os.path.join(workdir, "noop.js")
        with open(noop_js, "w", encoding="utf-8") as f:
            f.write("")

        run_hle(hle, ["--lib", "--module-name=my_module", "-d", input_dir, "-o", output_dir, "-j", noop_js])
        contents = collect_cj(output_dir)
        content = "\n".join(text for _, text in contents)

        for expected in ("AutoGenType0In订单", "AutoGenType0In库存"):
            if not re.search(r"\bpublic enum " + re.escape(expected) + r"\b", content):
                raise RuntimeError("compatible Unicode identifier {} was not generated".format(expected))
        if "AutoGenType0In__" in content:
            raise RuntimeError("Unicode identifier characters were collapsed to underscores")


def test_lib_module_name_escape(hle):
    if os.name == "nt":
        return
    stem = 'evil";\npublic let audit_marker = 1;\nenum B ${x}'
    with tempfile.TemporaryDirectory() as workdir:
        input_dir = os.path.join(workdir, "in")
        output_dir = os.path.join(workdir, "out")
        json_dir = os.path.join(output_dir, "json", "arkts")
        os.makedirs(input_dir)
        os.makedirs(json_dir)

        ark_file_name = stem + ".d.ts"
        dts_path = os.path.join(input_dir, ark_file_name)
        write_dts(dts_path)
        write_json(os.path.join(json_dir, json_name_for(ark_file_name)), STATIC_CLASS_JSON)

        noop_js = os.path.join(workdir, "noop.js")
        with open(noop_js, "w", encoding="utf-8") as f:
            f.write("")

        run_hle(hle, ["--lib", "--module-name=my_module", "-i", dts_path, "-o", output_dir, "-j", noop_js])
        contents = collect_cj(output_dir)
        content = "\n".join(text for _, text in contents)

        if "getClassConstructorObj(" not in content:
            raise RuntimeError("static class case did not generate getClassConstructorObj call")
        if "\npublic let audit_marker = 1;" in content:
            raise RuntimeError("unterminated string literal allowed declaration injection")
        if "\\npublic let audit_marker = 1;" not in content:
            raise RuntimeError("expected escaped newline payload was not generated")
        if '\\"' not in content:
            raise RuntimeError("expected escaped quote in generated module name")
        if "\\${x}" not in content:
            raise RuntimeError("expected escaped interpolation marker in generated module name")


def collect_all_cj(root):
    # Unlike collect_cj, helper .cj files are kept: their package declarations
    # come from the same derived module name and must be checked as well.
    contents = []
    for dirpath, _, filenames in os.walk(root):
        for name in filenames:
            if name.endswith(".cj"):
                path = os.path.join(dirpath, name)
                with open(path, "r", encoding="utf-8", errors="replace") as f:
                    contents.append((path, f.read()))
    if not contents:
        raise RuntimeError("no generated .cj file found under {}".format(root))
    return contents


def assert_legal_package_lines(contents):
    # The package declaration must be a full legal line: payload text after the
    # package name (e.g. "; public let audit_marker = 1") fails the match, and
    # the marker must never survive as a standalone declaration on another line.
    for path, text in contents:
        package_lines = []
        residue = []
        for line in text.splitlines():
            if line.strip().startswith("package"):
                package_lines.append(line)
                if not re.fullmatch(r"package \w+(\.\w+)*\s*", line.strip()):
                    raise RuntimeError(
                        "illegal package declaration in {}: {}".format(path, line.strip()))
            else:
                residue.append(line)
        if not package_lines:
            raise RuntimeError("no package declaration found in {}".format(path))
        if re.search(r"\blet audit_marker\b", "\n".join(residue)):
            raise RuntimeError(
                "injected audit_marker declaration outside package line in {}".format(path))


def run_lib_derived_package_case(hle, stem):
    with tempfile.TemporaryDirectory() as workdir:
        input_dir = os.path.join(workdir, "in")
        output_dir = os.path.join(workdir, "out")
        json_dir = os.path.join(output_dir, "json", "arkts")
        os.makedirs(input_dir)
        os.makedirs(json_dir)

        ark_file_name = stem + ".d.ts"
        dts_path = os.path.join(input_dir, ark_file_name)
        write_dts(dts_path)
        write_json(os.path.join(json_dir, json_name_for(ark_file_name)), UNION_JSON)

        noop_js = os.path.join(workdir, "noop.js")
        with open(noop_js, "w", encoding="utf-8") as f:
            f.write("")

        # --lib without --module-name: hle must sanitize the directory/file
        # name into a legal Cangjie package name in every generated .cj,
        # including the three helper files.
        run_hle(hle, ["--lib", "-i", dts_path, "-o", output_dir, "-j", noop_js])
        assert_legal_package_lines(collect_all_cj(output_dir))


def test_lib_package_name_from_filename(hle):
    run_lib_derived_package_case(hle, MALICIOUS_PACKAGE_STEM)
    run_lib_derived_package_case(hle, HYPHEN_PACKAGE_STEM)


def main():
    hle = find_hle()
    checks = [
        ("union injection", test_union_injection),
        ("anonymous object injection", test_anonymous_object_injection),
        (".d.ets extension", test_dets_extension),
        ("empty/pure-invalid stem fallback", test_empty_and_invalid_stems),
        ("directory prefix injection", test_directory_prefix_injection),
        ("non-ASCII filename", test_non_ascii_filename),
        ("posix boundary filename", test_posix_boundary_filename),
        ("Unicode filenames stay distinct", test_unicode_filenames_stay_distinct),
        ("--lib module name escaping", test_lib_module_name_escape),
        ("--lib package name from filename", test_lib_package_name_from_filename),
    ]
    union_content = ""
    for name, check in checks:
        result = check(hle)
        if result:
            union_content = result
        print("PASS: " + name)

    enum_match = re.search(r"\bpublic enum (AutoGenType\d+In\w+) \{", union_content, flags=re.UNICODE)
    if not enum_match:
        raise RuntimeError("sanitized enum name not found in union case")
    print("hle filename injection check: OK")
    print("sanitized enum name: " + enum_match.group(1))
    print("injected declaration detected: no")


if __name__ == "__main__":
    try:
        main()
    except Exception as exc:
        print("FAIL: {}".format(exc))
        sys.exit(1)
