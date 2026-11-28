SOURCES = $(shell find src -name '*.s')
TARGET = build/main

AS = as
LD = ld
OBJS = $(SOURCES:src/%.s=build/%.o)

all: $(TARGET)

$(TARGET): $(OBJS) | build
	@echo "LD	$@"
	@$(LD) $(OBJS) -o $(TARGET)

build/%.o: src/%.s | build
	@echo "AS	$<"
	@$(AS) $< -o $@ -g

build:
	@echo "MKDIR	$@"
	@mkdir build/

clean:
	@echo "CLEANING..."
	@rm -rf build/*

.PHONY: all clean
