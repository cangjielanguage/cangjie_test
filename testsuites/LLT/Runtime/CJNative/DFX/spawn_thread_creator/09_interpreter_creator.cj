// Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

// (Linux and x86) DEPENDENCE: ../../RuntimeApi/runtime_api_test.h
// (Linux and x86) EXEC: %clang -std=c11 -pthread -shared -fPIC -fno-omit-frame-pointer creator_bridge.c %cffi_runtime_link -o libcreator_bridge.so
// (Linux and x86) EXEC: %compiler %cmp_opt -g %compile_shared_lib_opt creator_fixture.cj -L. -lcreator_bridge -o libcreator_fixture.so
// (Linux and x86) EXEC: %clang -std=c11 -L. -lcreator_bridge %cffi_runtime_link -o %output
// (Linux and x86) RUN-EXEC-PIPE: %run %run_opt %output %run_args 2>&1 | compare %f
// ASSERT: regex ^interpreter child frames: 1, .*CreatorChild.*creator_fixture\.cj:
// ASSERT: scan interpreter child completed
// ASSERT: scan-not An exception has occurred

// SEPARATE-FILE: creator_fixture.cj
package creator_fixture

public class Payload {}

foreign func CompleteChild(): Unit

@C
public func CreatorChild(_: CPointer<Unit>, _: CPointer<Unit>): Unit {
    let trace = Exception().getStackTrace()
    println("interpreter child frames: ${trace.size}, ${trace[0]}")
    unsafe { CompleteChild() }
}

// SEPARATE-FILE: creator_bridge.c
#define _POSIX_C_SOURCE 200809L

#include <assert.h>
#include <errno.h>
#include <semaphore.h>
#include <stdio.h>
#include <time.h>

#include "runtime_api_test.h"

struct InterpreterParam {
    const char *interpreterLibName;
    int interpreterArgsCount;
    const char *const *interpreterArgs;
    void *appLibHandle;
};
enum RTErrorCode InitCJInterpreter(const struct InterpreterParam *param);

// The daily SDK omits the interpreter headers. These declarations mirror the
// bridge interface v2 and the CJNative interface v4 prefix in RTInterface.h.
struct TypeInfo;
struct ExtensionData;
struct FrameDesc {
    const void *fp;
    const void *ip;
};

struct InterpreterInterface {
    int64_t version;
    size_t threadDataSize;
    uintptr_t c2iStubStart;
    uintptr_t c2iStubEnd;
    uintptr_t i2iAdapterStart;
    uintptr_t i2iAdapterEnd;
    void (*iterateFrames)(void *, void (*)(void *, void *), void *);
    void (*visitFrameRootsExpansion)(void *, struct FrameDesc, const void *, const void *, const void *);
    void (*visitFrameRootsMarking)(void *, struct FrameDesc, const void *);
    void (*visitFrameRootsAdjusting)(void *, struct FrameDesc, const void *, const void *);
    void (*visitGlobalRoots)(const void *);
    void (*cjThreadOnStart)(void *);
    void (*cjThreadOnDestroy)(void *);
};

struct NativeInterface {
    int64_t version;
    void *appLibHandle;
    size_t carrierSpecificOffset;
    size_t cjThreadSpecificOffset;
    void *(*newCJThread)(void *, void *, void *);
    void *(*newCJThreadNoReturn)(void *, void *, void *, struct TypeInfo *);
    struct TypeInfo *(*typeInfo)(const char *);
    void *(*typeTemplate)(const char *);
    struct TypeInfo *(*getOrCreateTypeInfo)(void *, uint32_t, struct TypeInfo **);
    uint32_t (*getInstanceSize)(struct TypeInfo *);
    void **(*getMTable)(struct TypeInfo *, struct TypeInfo *);
    struct TypeInfo *(*getMethodOuterTI)(struct TypeInfo *, struct TypeInfo *, uint64_t);
    void (*updateVMT)(struct TypeInfo *, struct TypeInfo *, struct ExtensionData *);
    uint32_t (*getTypeInfoUUID)(struct TypeInfo *);
    void *(*objectAlloc)(struct TypeInfo *);
};

static struct NativeInterface nativeApi;
static sem_t childDone;

static void OnThread(void *data) { (void)data; }
static void IgnoreGlobalRoots(const void *visitor) { (void)visitor; }

int interpreter_bridge_init(struct InterpreterInterface *interpreter, struct NativeInterface *native,
                            int argc, const char *const *argv)
{
    (void)argc;
    (void)argv;
    if (interpreter->version != 2 || native->version != 4 || sem_init(&childDone, 0, 0) != 0) {
        return 1;
    }
    nativeApi = *native;
    interpreter->cjThreadOnStart = OnThread;
    interpreter->cjThreadOnDestroy = OnThread;
    interpreter->visitGlobalRoots = IgnoreGlobalRoots;
    return 0;
}

static void *StartChild(void *entry)
{
    struct TypeInfo *payloadType = nativeApi.typeInfo("creator_fixture:Payload");
    assert(payloadType != NULL);
    void *payload = nativeApi.objectAlloc(payloadType);
    assert(payload != NULL);
    return nativeApi.newCJThread(entry, payload, NULL);
}

void CompleteChild(void) { sem_post(&childDone); }

int main(void)
{
    const struct RuntimeParam config = {.logParam = {.logLevel = RTLOG_OFF}};
    const struct InterpreterParam interpreter = {.interpreterLibName = "libcreator_bridge.so"};
    assert(InitCJInterpreter(&interpreter) == E_STATE);
    assert(InitCJRuntime(&config) == E_OK);
    assert(InitCJInterpreter(NULL) == E_ARGS);
    assert(InitCJInterpreter(&interpreter) == E_OK);
    assert(LoadCJLibraryWithInit("libcreator_fixture.so") == E_OK);

    void *entry = FindCJSymbol("libcreator_fixture.so", "CreatorChild");
    assert(entry != NULL);
    CJThreadHandle parent = RunCJTask(StartChild, entry);
    assert(parent != NULL);
    void *child = NULL;
    assert(GetTaskRetWithTimeout(parent, &child, INT64_C(5000000000)) == E_OK && child != NULL);
    ReleaseHandle(parent);
    struct timespec deadline;
    assert(clock_gettime(CLOCK_REALTIME, &deadline) == 0);
    deadline.tv_sec += 5;
    int status;
    do {
        status = sem_timedwait(&childDone, &deadline);
    } while (status != 0 && errno == EINTR);
    assert(status == 0);
    assert(FiniCJRuntime() == E_OK);
    assert(InitCJInterpreter(&interpreter) == E_STATE);
    puts("interpreter child completed");
}
