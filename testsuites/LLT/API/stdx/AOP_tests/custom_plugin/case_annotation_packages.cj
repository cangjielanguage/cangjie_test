// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// LEVEL: 0
// DEPENDENCE: plugin_annotation_name.cj ../../../../compiler/CHIR/annotation/same_name_imports
// EXEC: %compiler %cmp_opt %compile_lib_opt same_name_imports/types.cj -o libtypes.%lib_extension
// EXEC: %compiler %cmp_opt %compile_lib_opt same_name_imports/functions.cj -o libfunctions.%lib_extension
// EXEC-PIPE-0: export LD_LIBRARY_PATH=$CANGJIE_HOME/tools/lib:$LD_LIBRARY_PATH && %compiler -L $CANGJIE_STDX_PATH -lstdx.chir -lstdx.plugin.manager -lstdx --import-path $CANGJIE_STDX_PATH %compile_shared_lib_opt plugin_annotation_name.cj -o libplugin_annotation_name.%dylib_suffix
// EXEC-PIPE-0: export LD_LIBRARY_PATH=$CANGJIE_HOME/tools/lib:$CANGJIE_STDX_PATH:$LD_LIBRARY_PATH && %compiler %cmp_opt %compile_lib_opt %f -o libvalid.%lib_extension --plugin=./libplugin_annotation_name.%dylib_suffix 2>&1 | compare %f
// EXEC-PIPE-0: export LD_LIBRARY_PATH=$CANGJIE_HOME/tools/lib:$CANGJIE_STDX_PATH:$LD_LIBRARY_PATH && %compiler %cmp_opt %disableReflection %compile_lib_opt %f -o libvalid.%lib_extension --plugin=./libplugin_annotation_name.%dylib_suffix 2>&1 | compare %f
// ASSERT: scan-1 annotation name: Tag\n

import types.Tag
import functions.Tag as FunctionTag

@Tag
public class Item {}

@FunctionTag
public func original() {}
