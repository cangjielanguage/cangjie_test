// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Regression test for strict literal validation and string-literal type parsing.
export interface LitEdges {
    /** @default 01 */
    badZero?: string;
    /** @default 1e+3 */
    badExp?: string;
}

export declare const BAD_ZERO = 01;
export declare const BAD_EXP = 1e+3;

export enum BadNumericEnum {
    A = 01,
}

export type QuoteStringAlias = 'a"b';
