CC ?= gcc
BISON ?= bison
FLEX ?= flex

.PHONY: all clean
all: build/parser

build/parser: src/project.l src/project.y
	mkdir -p build
	cd build && $(FLEX) -o lex.yy.c ../src/project.l
	cd build && $(BISON) -d -o parser.c ../src/project.y
	$(CC) -std=gnu11 -Wall -o $@ build/parser.c

clean:
	rm -rf build
