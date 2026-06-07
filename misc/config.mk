# Directories
export BUILD_DIR := $(PROJECT)/build
export DOCS_DIR  := $(PROJECT)/docs
export MISC_DIR  := $(PROJECT)/misc
export SRC_DIR   := $(PROJECT)/src
export BOOT_DIR  := $(PROJECT)/boot

export BIN_DIR    := $(BUILD_DIR)/bin
export OBJ_DIR    := $(BUILD_DIR)/obj
export DEBUG_DIR  := $(BUILD_DIR)/debug
export STATS_FILE := $(BUILD_DIR)/stats.log

export OBJ_DIR16      := $(OBJ_DIR)/16
export OBJ_DIR32      := $(OBJ_DIR)/32
export OBJ_DIR64      := $(OBJ_DIR)/64
export OBJ_DIR_COMMON := $(OBJ_DIR)/common

export DEBUG_DIR16 := $(DEBUG_DIR)/16
export DEBUG_DIR32 := $(DEBUG_DIR)/32
export DEBUG_DIR64 := $(DEBUG_DIR)/64

export SCRIPTS_DIR := $(MISC_DIR)/scripts

export BIOS_DIR     := $(SRC_DIR)/firmware/BIOS
export BOOT16_DIR   := $(SRC_DIR)/boot16
export BOOT32_DIR   := $(SRC_DIR)/boot32
export BOOT64_DIR   := $(SRC_DIR)/boot64
export FIRMWARE_DIR := $(SRC_DIR)/firmware

export CONFIG_FILE := $(MISC_DIR)/config.mk

# Tools
export ASM         = nasm
export CC32        = zig cc
export CC64        = zig cc
export LD32       = zig ld.lld -m elf_i386
export LD64       = zig ld.lld -m elf_x86_64
export OBJ_CPY     = llvm-objcopy
export OBJ_DMP     = llvm-objdump
export DISASM      = ndisasm
export EMULATOR32 := qemu-system-i386
export EMULATOR64 := qemu-system-x86_64

# Flags
export ASM_FLAGS    = -W+all -W+error -W+orphan-labels -W+macro-params
export ASM_FORMAT32 = -f elf32
export ASM_FORMAT64 = -f elf64

export CC_FLAGS = \
    -Wall -Wextra -Werror                   \
    -nostdlib -fno-builtin -ffreestanding   \
    -mno-sse -mno-sse2 -mno-mmx -mno-3dnow  \
    -mno-avx -mno-avx2                      \
    -mno-red-zone                           \
    -fdata-sections -ffunction-sections     \
    -fno-pic -fno-pie                       \
    -fno-sanitize=undefined                 \
    -fno-stack-protector                    \
    -pedantic -std=c11                      \
    -O0
# @TODO: -mcmodel=small — 64-bit only; append to CC_FLAGS64 when ready.

export CC_FLAGS32 = -target x86-freestanding-none    -m32
export CC_FLAGS64 = -target x86_64-freestanding-none -m64

export LD_FLAGS      = --gc-sections
export OBJ_CPY_FLAGS = -O binary
export OBJ_DMP_FLAGS = -D --visualize-jumps --start-address=0x7E00
export EMUL_FLAGS    = -m 128M -serial stdio -machine pc
export FS_FAT12_ARGS = -a -F 12 -S 512 -s 1 -r 224 -R 1
export FS_FAT16_ARGS = -a -F 16 -S 512 -s 8 -r 512 -R 4
export FS_FAT32_ARGS = -a -F 32 -S 512 -s 4        -R 32
