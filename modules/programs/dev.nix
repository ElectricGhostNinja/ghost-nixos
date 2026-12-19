# Development tooling (per-user via home-manager).
# Each language gets its toolchain + the language server Emacs' eglot looks
# for (see NeoSimple init.el), plus the usual formatter/debugger.
{
  flake.modules.homeManager.dev =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        # C / C++ — gcc owns cc/c++; clang-tools only adds clangd, clang-format, clang-tidy
        gcc
        gdb
        gnumake
        cmake
        pkg-config
        clang-tools

        # C#
        dotnet-sdk
        csharp-ls

        # Rust
        rustc
        cargo
        rust-analyzer
        clippy
        rustfmt

        # Lua
        lua-language-server
        stylua

        # Python
        python3
        pyright
        ruff

        # Zig
        zig
        zls

        # Go
        go
        gopls
        delve

        opencode
        neovim
      ];

      # Rust's language server needs the std sources to index the standard library.
      home.sessionVariables.RUST_SRC_PATH = "${pkgs.rustPlatform.rustLibSrc}";
    };
}
