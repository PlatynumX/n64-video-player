BUILD_DIR=build
include $(N64_INST)/include/n64.mk

TARGET=n64video-r1
src = main.c

all: $(TARGET).z64

$(TARGET).z64: N64_ROM_TITLE="N64 Video Player r1"
$(TARGET).z64: $(BUILD_DIR)/$(TARGET).elf

$(BUILD_DIR)/$(TARGET).elf: $(src:%.c=$(BUILD_DIR)/%.o)

clean:
	rm -rf $(BUILD_DIR) $(TARGET).z64

-include $(wildcard $(BUILD_DIR)/*.d)

.PHONY: all clean
