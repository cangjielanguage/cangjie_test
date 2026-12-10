/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2026. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */
#include <errno.h>
#include <fcntl.h>
#include <stdint.h>

/* Inspect the calling process, not a shell's /proc/self/fd. Keep the scan bounded. */
int64_t CountLaunchTestDescriptors(void)
{
    int64_t count = 0;
    for (int fd = 0; fd < 4096; ++fd) {
        errno = 0;
        if (fcntl(fd, F_GETFD) != -1) {
            ++count;
        } else if (errno != EBADF) {
            return -1;
        }
    }
    return count;
}
