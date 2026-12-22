// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// Regression test for d.ts-derived text injection into generated Cangjie code.
export interface Injection$Interface {
    // Property name with quote/semicolon/import payload.
    "a); import std.process.*; //": string;
    // Method name with quote/semicolon/import payload.
    "b); import std.process.*; //"(v: string): void;
    // Expression default value must be rejected.
    /** @default "a"+evil()+"1" */
    defaultEvil?: string;
    // Valid string default value with quote and dollar sign must be re-escaped.
    /** @default "a\"b$c" */
    defaultSafe?: string;
}

export interface InjectionDefaults {
    /** @default "a"+evil()+"1" */
    evilDefault?: string;
    /** @default "a\"b$c" */
    safeDefault?: string;
}

// String enum values with quotes and injection payload.
export enum InjectionEnum {
    Normal = "normal",
    Quote = "x\"y",
    Injection = "1); import std.process.*; //"
}

// String literal union type with injection payload.
export type InjectionUnion = "a); import std.process.*; //" | "normal";

// Const literal and unsupported expression initializer.
export declare const INJECTION_CONST = "a\"b$c";
export declare const INJECTION_EXPR = "a"+evil()+"1";
