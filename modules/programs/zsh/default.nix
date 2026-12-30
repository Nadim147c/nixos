{ lib, ... }:
let
  inherit (lib.lists) flatten;
  inherit (lib.modules) mkAfter;
  inherit (lib.strings) join concatMapAttrsStringSep;
  inherit (lib.filesystem) listFilesRecursive;
  inherit (lib.x) opt;
in
{
  flake.tree.nixos.base.common =
    { config, pkgs, ... }:
    let
      makeSource =
        let
          makeZshInitScript = pkgs.mkInitScript {
            targetShell = pkgs.zsh;
            extension = "zsh";
            userDirs = {
              home = config.hj.directory;
              config = config.hj.xdg.config.directory;
              cache = config.hj.xdg.cache.directory;
              data = config.hj.xdg.data.directory;
              state = config.hj.xdg.state.directory;
            };
          };
        in
        name: value: "source ${makeZshInitScript name value}";

      extraInit = concatMapAttrsStringSep "\n" makeSource config.programs.zsh.init;

      isPluginZSH = p: (builtins.match ".*\\.plugin\\.zsh" p) != null;
      # recusivily find *.plugin.zsh file to source theme!
      pluginFiles =
        [
          pkgs.zsh-fzf-tab
          pkgs.zsh-fast-syntax-highlighting
          pkgs.zsh-autosuggestions
        ]
        |> map listFilesRecursive
        |> flatten
        |> builtins.filter isPluginZSH
        |> map (p: "source ${p}")
        |> join "\n";
    in
    {
      options.programs.zsh.init = opt.attrs.block { };

      config.programs.zsh.interactiveShellInit = mkAfter /* bash */ ''
        ${extraInit}
        ${pluginFiles}
      '';
    };

  flake.tree.nixos.base.zsh = { config, ... }: {
    programs.zsh = {
      enable = true;
      histFile = "${config.hj.xdg.data.directory}/zsh/history";
      enableCompletion = true;
      histSize = 100000;
      interactiveShellInit = mkAfter /* bash */ ''
        zstyle ':completion:*:git-checkout:*' sort false
        zstyle ':completion:*:descriptions' format '[%d]'
        zstyle ':completion:*' list-colors ''${(s.:.)LS_COLORS}
        zstyle ':completion:*' menu no
        zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always $realpath'
        zstyle ':fzf-tab:*' fzf-flags --bind=tab:accept --border=none
        zstyle ':fzf-tab:*' use-fzf-default-opts yes
        zstyle ':fzf-tab:*' switch-group '<' '>'
        zstyle ':fzf-tab:*' fzf-command ftb-tmux-popup
        zstyle ':fzf-tab:*' popup-min-size 80 12
      '';
    };

    hj.files.".zshrc".source = config.environment.etc."zshrc".source;
  };
}
