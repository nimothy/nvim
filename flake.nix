{
  description = "Sabine Neovim config";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      packages = forAllSystems (
        system:
        let
          pkgs = import nixpkgs {
            inherit system;
            # terraform is unfree
            config.allowUnfree = true;
          };
          tools = with pkgs; [
            basedpyright
            bash-language-server
            clang-tools
            curl
            dockerfile-language-server
            fd
            gcc
            git
            gnumake
            gnutar
            go
            gopls
            gzip
            imagemagick
            lazygit
            lua-language-server
            nixd
            nixfmt
            nodejs
            prettier
            python3
            ripgrep
            ruff
            rust-analyzer
            rustfmt
            shfmt
            stylua
            terraform
            terraform-ls
            tree-sitter
            unzip
            vscode-langservers-extracted
            vtsls
            wl-clipboard
            yaml-language-server
          ];
          neovim = pkgs.wrapNeovimUnstable pkgs.neovim-unwrapped {
            withNodeJs = true;
            withPython3 = true;
            withRuby = false;
            wrapRc = false;
            wrapperArgs = [
              "--suffix"
              "PATH"
              ":"
              (nixpkgs.lib.makeBinPath tools)
            ];
          };
        in
        {
          default = pkgs.writeShellApplication {
            name = "nvim";
            runtimeInputs = [ pkgs.coreutils ];
            meta.mainProgram = "nvim";
            text = ''
              conf="''${XDG_CONFIG_HOME:-$HOME/.config}/sabine"
              mkdir -p "$conf"
              # The tree is read-only. vim.pack rewrites the lockfile, so that one is a copy.
              ln -sfnT ${self}/init.lua "$conf/init.lua"
              ln -sfnT ${self}/lua "$conf/lua"
              ln -sfnT ${self}/colors "$conf/colors"
              install -m 644 ${self}/nvim-pack-lock.json "$conf/nvim-pack-lock.json"
              export NVIM_APPNAME=sabine
              exec ${neovim}/bin/nvim "$@"
            '';
          };
        }
      );
    };
}
