// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// EXEC: %compiler %local --test --mock=off %f -o %output
// EXEC: %compiler %local --export-for-test --mock=off --output-type=staticlib %f -o production.%middle
// EXEC: %compiler %local --test-only --mock=off %f production.%middle -o %output

main() {}
