// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// The compiler must replace a symbolic link at the path of an output file instead of writing
// through it to a file outside the output directory.
// https://gitcode.com/Cangjie/cangjie_compiler/issues/2562

// The links point to an existing file and to a file that does not exist.
// (Unix) EXEC: mkdir -p out1 && echo KEEP > keep.txt
// (Unix) EXEC: ln -sf ../keep.txt out1/output_symlink.cjo
// (Unix) EXEC: ln -sf ../missing_flag.txt out1/output_symlink.cjo.flag
// (Unix) EXEC: %compiler %cmp_opt %f --output-type=staticlib --output-dir=out1
// (Unix) EXEC: test "$(cat keep.txt)" = KEEP
// (Unix) EXEC: test ! -e missing_flag.txt
// (Unix) EXEC: test ! -L out1/output_symlink.cjo && test -s out1/output_symlink.cjo

// The link of the cjo file points to a file that does not exist.
// (Unix) EXEC: mkdir -p out2 && ln -sf ../missing.txt out2/output_symlink.cjo
// (Unix) EXEC: %compiler %cmp_opt %f --output-type=staticlib --output-dir=out2
// (Unix) EXEC: test ! -e missing.txt
// (Unix) EXEC: test ! -L out2/output_symlink.cjo && test -s out2/output_symlink.cjo

// A link to the output directory itself is still followed.
// (Unix) EXEC: mkdir -p real && ln -sfn real out3
// (Unix) EXEC: %compiler %cmp_opt %f --output-type=staticlib --output-dir=out3
// (Unix) EXEC: test -L out3 && test -s real/output_symlink.cjo

package output_symlink

public func f(): Int64 {
    1
}
