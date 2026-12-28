# Notes


### LspInstall
#### c/c++
- lsp: clangd
- format: clang-format
- debug: gdb 14+ (compile with `-g -O0`)

#### lua
- lsp: [lua-language-server](https://github.com/LuaLS/lua-language-server)
- format: [style-lua](https://github.com/JohnnyMorganz/StyLua)

### rust
- lsp: [rust-analyzer](https://github.com/rust-lang/rust-analyzer)
- formatter: [rustfmt](https://github.com/rust-lang/rustfmt)

#### bash
- lsp: [bash-lsp](https://github.com/bash-lsp/bash-language-server)
- format: [shfmt](https://github.com/mvdan/sh)

### markdown
- lsp: [huntsman](https://github.com/artempyanykh/marksman?tab=readme-ov-file)

### python
- lsp: [pyright](https://github.com/microsoft/pyright)
- format: [ruff](https://pypi.org/project/ruff/)

### java
- lsp: [jdtls](https://download.eclipse.org/jdtls/milestones/) unpacked to `~/.local/share/jdtls`, with `bin/jdtls` linked into `PATH` (needs Java 21+)
- lombok (optional): [lombok.jar](https://projectlombok.org/download) in `~/.local/share/jdtls`
- debug + test: `:MasonInstall java-debug-adapter java-test`

### assembly
- lsp: [asm-lsp](https://github.com/bergercookie/asm-lsp)

### lisp
- lsp [cl-lsp](https://github.com/cxxxr/cl-lsp)
