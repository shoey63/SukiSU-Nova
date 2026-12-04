# SPDX-License-Identifier: GPL-2.0-only
#
# Kernel API compatibility probes for the unity build.
# Each probe inspects the target kernel's own headers/sources, so vendor
# backports are detected even when LINUX_VERSION_CODE is unchanged.
# Included from kernel/Kbuild.

ifeq ($(shell grep -q " current_sid(void)" $(srctree)/security/selinux/include/objsec.h; echo $$?),0)
CFLAGS_core/init.o += -DKSU_COMPAT_HAS_CURRENT_SID
endif

ifeq ($(shell grep -q "struct selinux_state " $(srctree)/security/selinux/include/security.h; echo $$?),0)
CFLAGS_core/init.o += -DKSU_COMPAT_HAS_SELINUX_STATE
endif

# 3.10/4.4 put_entry() copies without checking fp->len; 4.14+ rejects an
# undersized buffer.  The legacy serializer uses this to choose between a
# retry-only path and a guarded first attempt.
ifeq ($(shell grep -q "if (len > fp->len)" $(srctree)/security/selinux/ss/policydb.h 2>/dev/null; echo $$?),0)
CFLAGS_core/init.o += -DKSU_COMPAT_POLICY_WRITE_BOUNDS
endif

# UL, look for iterate_dir on fs/readdir.c
ifeq ($(shell grep -q "^int iterate_dir" $(srctree)/fs/readdir.c 2>/dev/null; echo $$?),0)
$(info -- KernelSU/compat: iterate_dir found!)
CFLAGS_core/init.o += -DKSU_HAS_ITERATE_DIR
endif

ifeq ($(shell grep -q "struct type_datum \*\*type_val_to_struct;" $(srctree)/security/selinux/ss/policydb.h; echo $$?),0)
CFLAGS_core/init.o += -DKSU_TYPE_VAL_TO_STRUCT
endif

# half-assed-backport from 5.1
ifeq ($(shell grep -q "struct type_datum \*\*type_val_to_struct_array;" $(srctree)/security/selinux/ss/policydb.h; echo $$?),0)
CFLAGS_core/init.o += -DKSU_TYPE_VAL_TO_STRUCT_ARRAY
endif

# branch link hook vfs_statx, this newer version uses struct filename
ifeq ($(shell grep "int vfs_statx" $(srctree)/fs/stat.c 2>/dev/null | grep -q "struct filename" 2>/dev/null; echo $$?),0)
# $(info -- KernelSU/compat: vfs_statx has struct filename argument!)
CFLAGS_core/init.o += -DKSU_HAS_VFS_STATX2
endif

# branch link hook, do_faccessat
ifeq ($(shell grep "long do_faccessat" $(srctree)/fs/open.c 2>/dev/null | grep -q "flags" 2>/dev/null; echo $$?),0)
# $(info -- KernelSU/compat: do_faccessat has flags argument!)
CFLAGS_core/init.o += -DKSU_HAS_FACCESSAT2
endif

# UL, look for read_iter on f_op struct
ifeq ($(shell grep -q "read_iter" $(srctree)/include/linux/fs.h 2>/dev/null; echo $$?),0)
$(info -- KernelSU/compat: f_op->read_iter found!)
CFLAGS_core/init.o += -DKSU_HAS_FOP_READ_ITER
endif
