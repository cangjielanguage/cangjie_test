# Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
# This source file is part of the Cangjie project, licensed under Apache-2.0
# with Runtime Library Exception.
# See https://cangjie-lang.cn/pages/LICENSE for license information.

"""Recreate the optional EnumCtorInfo field omitted by older CHIR writers."""
import struct
import subprocess
import sys
from pathlib import Path

reader, filename = sys.argv[1:]
original = Path(filename).read_bytes()
data = bytearray(original)

def u32(pos):
    return struct.unpack_from("<I", data, pos)[0]

def target(pos):
    return pos + u32(pos)

def vtable(table):
    return table - struct.unpack_from("<i", data, table)[0]

def field(table, index):
    vt = vtable(table)
    slot = 4 + 2 * index
    if slot >= struct.unpack_from("<H", data, vt)[0]:
        return 0
    offset = struct.unpack_from("<H", data, vt + slot)[0]
    return table + offset if offset else 0

def omit_field(table, index):
    vt = vtable(table)
    size = struct.unpack_from("<H", data, vt)[0]
    assert 4 + 2 * index < size
    # Copy the vtable so other tables sharing the original are unaffected.
    copy = bytearray(data[vt:vt + size])
    struct.pack_into("<H", copy, 4 + 2 * index, 0)
    new_vt = len(data)
    data.extend(copy)
    struct.pack_into("<i", data, table, table - new_vt)

root = u32(0)
# FlatBuffers expands each union vector into a kind vector and a table vector.
kinds = target(field(root, 9))
definitions = target(field(root, 10))
assert u32(kinds) == u32(definitions)
count = 0
for i in range(u32(kinds)):
    if data[kinds + 4 + i] != 1:  # CustomTypeDefElem.EnumDef
        continue
    enum = target(definitions + 4 + 4 * i)
    base = target(field(enum, 0))
    name = target(field(base, 3))
    if data[name + 4:name + 4 + u32(name)] != b"E":
        continue
    ctors = target(field(enum, 1))
    for j in range(u32(ctors)):
        ctor = target(ctors + 4 + 4 * j)
        assert field(ctor, 3)
        omit_field(ctor, 3)
        count += 1
assert count == 2
Path("legacy_enum.chir").write_bytes(data)
result = subprocess.run([reader, "legacy_enum.chir"], capture_output=True, text=True)
assert result.returncode == 0, result.stdout + result.stderr

# An optional AnnoInfo table with no mangledName must be safe in release builds too.
data = bytearray(original)
count = 0
for i in range(u32(kinds)):
    if data[kinds + 4 + i] != 1:
        continue
    enum = target(definitions + 4 + 4 * i)
    base = target(field(enum, 0))
    name = target(field(base, 3))
    if data[name + 4:name + 4 + u32(name)] != b"E":
        continue
    ctors = target(field(enum, 1))
    for j in range(u32(ctors)):
        ctor = target(ctors + 4 + 4 * j)
        annotation = target(field(ctor, 3))
        omit_field(annotation, 0)
        count += 1
assert count == 2
Path("missing_name_enum.chir").write_bytes(data)
result = subprocess.run([reader, "missing_name_enum.chir"], capture_output=True, text=True)
assert result.returncode == 0, result.stdout + result.stderr
