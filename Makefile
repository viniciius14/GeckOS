export PROJECT:=$(abspath $(dir $(lastword $(MAKEFILE_LIST))))

include $(PROJECT)/misc/config.mk

# User inputs
# Supported file systems: FAT12 FAT16 FAT32
export FILE_SYSTEM ?=FAT12
# Supported architecture bits: BITS32 BITS64
export ARCH_BITS   ?=BITS32
# Supported bootloaders: GRUB # @TODO GBL LIMINE
export BOOTLOADER  ?=GRUB
# For FAT12 max size is 11
export KERNEL_NAME ?=GeckOS

export DEFINES = -D$(FILE_SYSTEM) -D$(ARCH_BITS) -D$(BOOTLOADER) -D$(KERNEL_NAME)

# Dubious design choice, however, if we ensure that there are no files with the same name we can do this
export INCLUDE_DIRS = $(foreach dir, $(shell find $(SRC_DIR) -type d), -I$(dir))

# Current target
ifeq ($(BOOTLOADER), GRUB)
	TARGET = $(BUILD_DIR)/GeckOS_$(ARCH_BITS).iso
else ifeq ($(BOOTLOADER), GBL)
	TARGET = $(BUILD_DIR)/GeckOS_$(FS)_$(ARCH_BITS).img
endif

ifeq ($(ARCH_BITS), BITS32)
    export ASM_FORMAT := $(ASM_FORMAT32)
    export CC         := $(CC32)
    export CC_FORMAT  := $(CC_FLAGS32)
    export LD         := $(LD32)
    export EMULATOR   := $(EMULATOR32)
else
    export ASM_FORMAT := $(ASM_FORMAT64)
    export CC         := $(CC64)
    export CC_FORMAT  := $(CC_FLAGS64)
    export LD         := $(LD64)
    export EMULATOR   := $(EMULATOR64)
endif

SOURCE_FILES = $(shell find $(SRC_DIR) -name '*.c' -o -name '*.h')

.PHONY: GeckOS run format lint analyze clean

GeckOS: dirs bootloader kernel
ifeq ($(BOOTLOADER), GRUB)
# @TODO: round about way of setting this up, not good
	@mkdir $(BUILD_DIR)/iso
	@mkdir $(BUILD_DIR)/iso/boot
	@cp -r $(BOOT_DIR)/grub $(BUILD_DIR)/iso/boot/.
	@cp $(BUILD_DIR)/kernel $(BUILD_DIR)/iso/boot/.
	@grub-mkrescue -o $(TARGET) $(BUILD_DIR)/iso/
	@rm -rf $(BUILD_DIR)/iso
else ifeq ($(BOOTLOADER), GBL)
# @TODO: here do whatever GBL requires
endif


run: GeckOS
# With grub we always create a CD iso and with GBL we create a Floppy/Hard Disk
# depending on the targeted filesystem
ifeq ($(BOOTLOADER), GRUB)
	@$(MAKE) runGrub
else ifeq ($(BOOTLOADER), GBL)
	@$(MAKE) runGBL
endif

format:
	@clang-format -style=file:$(MISC_DIR)/clang/.clang-format -i $(SOURCE_FILES)
	@echo "Formatting all .c and .h files..."

lint: compDatabase
	@clang-tidy --config-file=$(MISC_DIR)/clang/.clang-tidy -fix -p $(BUILD_DIR) $(SOURCE_FILES)

analyze: compDatabase
	@cppcheck --project=$(BUILD_DIR)/compile_commands.json --enable=all --inconclusive --quiet

clean:
	@rm -rf $(BUILD_DIR)

############################## End of user targets ##############################

runGrub:
	$(EMULATOR) -cdrom $(TARGET) $(EMUL_FLAGS)

runGBL:
ifeq ($(FS), FAT12)
	$(EMULATOR) -drive file=$(TARGET),format=raw,index=0,if=floppy $(EMUL_FLAGS)
else ifeq ($(FS), FAT16)
	$(EMULATOR) -drive file=$(TARGET),format=raw,index=0,if=ide $(EMUL_FLAGS)
else ifeq ($(FS), FAT32)
	$(EMULATOR) -drive file=$(TARGET),format=raw,index=0,if=ide $(EMUL_FLAGS)
endif

bootloader:
ifeq ($(BOOTLOADER), GBL)
	@$(MAKE) -C $(BOOT_DIR)/GBL/ FS=$(FS) BITS=$(ARCH_BITS) OUTPUT_DIR=$(BUILD_DIR)
endif

kernel:
	@echo "\n--- GeckOS Kernel ---\n"
	@$(MAKE) -C $(SRC_DIR)
	@echo "Linking $$(cd $(OBJ_DIR) && echo *.o)"
	@$(LD) $(LD_FLAGS) -T $(SRC_DIR)/linker.ld $(OBJ_DIR)/*.o -o $(BUILD_DIR)/kernel

dirs:
	@mkdir -p $(BIN_DIR)
	@mkdir -p $(OBJ_DIR)
	@mkdir -p $(DEBUG_DIR)

compDatabase: clean dirs
	@bear --output $(BUILD_DIR)/compile_commands.json -- make -B
