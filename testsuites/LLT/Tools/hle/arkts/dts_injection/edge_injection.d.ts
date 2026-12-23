// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Regression test for d.ts-derived injection and boundary semantics.
export interface DollarEdge {
    $: string;
}

export interface DefaultValueEdge {
    /** @defaultValue */
    dvBare?: string;

    /** @defaultValue "not-a-default" */
    dvQuoted?: string;
}

// First member begins with a single quote; member and case identifiers must match.
export type QuoteEdge = "'abc" | "normal";

// Numeric enum edges: unary plus and bitwise not.
export enum EnumEdgeNumeric {
    A = +1,
    B = ~1,
}

// String enum edges: comma inside string, single quotes inside string, string "0".
export enum EnumEdgeString {
    C = "foo,",
    D = "'abc'",
    E = "0",
}

// Nested comment payload: block comment with inner opener + line comment with closer.
/* /* */
// */ public func pwned(): Unit { println("pwned") }
export declare const NESTED_COMMENT_CONST = 1;
