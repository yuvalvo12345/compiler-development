# Compiler Front End

A collaborative compiler course project in C using Flex and Bison to process a custom programming language.

## Implemented concepts

- Lexical analysis of keywords, operators, literals, identifiers and comments.
- Grammar-driven parsing with precedence and associativity.
- Abstract syntax tree construction and tree printing.
- Structural checks for function declarations, ordered parameters, return statements and the main procedure.
- Diagnostic messages for lexical and syntactic errors.

## Build and run

Install GCC, Make, Flex and Bison on Linux.

```sh
make
./build/parser < examples/basic.txt
```

The parser reads source from standard input. A small illustrative input is included, but has not yet been validated with the unavailable toolchain. The original language specification is not redistributed. The repository contains the submitted lexer and parser source; later course phases are not represented unless added from their verified submissions.

## Attribution and status

Original collaborative coursework by Yuval Volevich and a course partner at SCE. Build instructions and documentation were added for this portfolio; source logic has not been rewritten. The Flex/Bison toolchain was not available in the preparation environment, so the proposed Makefile still needs to be verified on Linux. Publication permission was confirmed by the contributor.
