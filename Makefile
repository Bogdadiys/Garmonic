PROJECT = garmonic
PROJECT_DESCRIPTION = New project
PROJECT_VERSION = 0.1.0

DEPS = erlydtl

dep_erlydtl = git https://github.com/erlydtl/erlydtl.git                0.12.0

CONFIG ?= prod
RELX_OPTS = -o _rel/$(CONFIG) --sys_config $(CURDIR)/env/$(CONFIG).config

ifdef WINDOWS_BUILD
CC = /usr/bin/x86_64-w64-mingw32-gcc
C_SRC_OUTPUT_SHARED_EXTENSION = .dll
endif

include erlang.mk
