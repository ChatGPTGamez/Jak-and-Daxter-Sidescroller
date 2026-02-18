# Makefile (SDL3, C17)
# Builds a single executable from the src/ tree.

CC      ?= cc
CSTD    ?= -std=c17
WARN    ?= -Wall -Wextra -Wpedantic
OPT     ?= -O2
DBG     ?=
CFLAGS  ?= $(CSTD) $(WARN) $(OPT) $(DBG)
CPPFLAGS?= -Isrc
LDFLAGS ?=
LDLIBS  ?=

PKGCFG  ?= pkg-config
SDL_CFLAGS := $(shell $(PKGCFG) --cflags sdl3 2>/dev/null)
SDL_LIBS   := $(shell $(PKGCFG) --libs sdl3 2>/dev/null)

BIN     := game
BUILD   := build

SRC := \
  src/main.c \
  src/core/platform.c \
  src/core/time.c \
  src/core/input.c \
  src/core/assets.c \
  src/core/config.c \
  src/game/game.c \
  src/game/save.c \
  src/world/map.c \
  src/world/camera.c \
  src/world/triggers.c \
  src/entity/entity.c \
  src/entity/player.c \
  src/entity/enemy_base.c \
  src/entity/enemy_walker.c \
  src/entity/enemy_charger.c \
  src/entity/npc.c \
  src/entity/pickups.c \
  src/entity/projectiles.c \
  src/ui/hud.c \
  src/ui/menu.c \
  src/ui/dialog.c \
  src/audio/audio.c

OBJ := $(patsubst src/%.c,$(BUILD)/%.o,$(SRC))

.PHONY: all clean run print-vars

all: $(BIN)

$(BIN): $(OBJ)
	$(CC) $(LDFLAGS) -o $@ $^ $(SDL_LIBS) $(LDLIBS)

$(BUILD)/%.o: src/%.c
	@mkdir -p $(dir $@)
	$(CC) $(CPPFLAGS) $(CFLAGS) $(SDL_CFLAGS) -c -o $@ $<

run: $(BIN)
	./$(BIN)

clean:
	rm -rf $(BUILD) $(BIN)

print-vars:
	@echo "CC=$(CC)"
	@echo "CFLAGS=$(CFLAGS)"
	@echo "CPPFLAGS=$(CPPFLAGS)"
	@echo "SDL_CFLAGS=$(SDL_CFLAGS)"
	@echo "SDL_LIBS=$(SDL_LIBS)"
