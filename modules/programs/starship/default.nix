{
  self,
  inputs,
  lib,
  ...
}:
let
  inherit (lib.lists) singleton;
  inherit (lib.meta) getExe;
in
{
  perSystem = { pkgs, ... }: {
    packages.starship = inputs.wrappers.wrappers.starship.wrap {
      inherit pkgs;
      package = pkgs.starship;
      settings = {
        add_newline = false;

        format = /* bash */ ''
          $os$hostname$directory( [\[](red bold)$git_branch$hg_branch([:](green)$git_state$git_status)[\]](red bold))$nix_shell( $status)
          ([\[](bold)$shell[\]](bold) )($character)'';

        # keep-sorted start newline_separated=yes block=yes
        character = {
          success_symbol = "[󰁔](green bold)";
          error_symbol = "[󰁔](red bold)";
          vimcmd_symbol = "[](blue bold)";
          vimcmd_replace_one_symbol = "[/](yellow bold)";
          vimcmd_replace_symbol = "[/](yellow bold)";
          vimcmd_visual_symbol = "[|](green bold)";
        };

        continuation_prompt = "[  => ](green bold)";

        directory = {
          format = " [$path]($style)[$read_only]($read_only_style)";
          read_only_style = "red";
          style = "cyan bold";
          read_only = "  ";
          home_symbol = " ~";
          truncation_length = 2;
          truncate_to_repo = false;
          truncation_symbol = "…/";
        };

        git_branch = {
          format = "[$symbol$branch(:$remote_branch)]($style)";
          symbol = "";
          style = "red";
        };

        git_state.format = "([$state\\(($progress_current/$progress_total)\\)]($style))";

        git_status = {
          format = "($conflicted$staged$modified$deleted$renamed$untracked$stashed)($ahead_behind)";
          conflicted = "[ !$count! ](red bold)";
          ahead = "[↑\${count}](yellow bold)";
          behind = "[↓\${count}](yellow bold)";
          diverged = "[↑\${ahead_count}↓\${behind_count}](yellow bold)";
          untracked = "[!$count](cyan bold)";
          stashed = "[~$count](bold blue bold)";
          modified = "[+$count](yellow bold)";
          staged = "[+$count](green bold)";
          renamed = "[>$count](green bold)";
          deleted = "[-$count](red bold)";
        };

        hg_branch = {
          format = "[ $symbol$branch ]($style)";
          symbol = " ";
        };

        hostname = {
          format = "[\\($hostname\\)]($style) ";
          style = "yellow";
        };

        nix_shell = {
          disabled = false;
          format = "[ $name](bold blue)";
        };

        os = {
          format = "$symbol";
          disabled = false;
          symbols = {
            Arch = "[ ](#1793d1)";
            NixOS = "[ ](#F2F8FD)";
            Kali = "[ ](#EEEEEE)";
            Windows = "[ ](#0078D4)";
          };
        };

        shell = {
          format = "$indicator";
          fish_indicator = "[fish](#4EAD4E)";
          powershell_indicator = "pwsh";
          bash_indicator = "[bash](#FCFBFB)";
          cmd_indicator = "cmd";
          zsh_indicator = "[zsh](bold #4EAD4E)";
          nu_indicator = "[nu](#4E950B)";
          unknown_indicator = "shell?";
          disabled = false;
        };

        status =
          let
            escape = lib.splitString "" "()[]{}$" |> lib.filter (x: x != "") |> lib.escape;
          in
          {
            disabled = false;
            format = "[$symbol]($style)";
            map_symbol = true;
            symbol = escape "( T_T)";
            success_symbol = escape "(*'-')";
            not_executable_symbol = escape "( T_T)";
            not_found_symbol = escape "( >_<)";
            sigint_symbol = escape "( o_o)";
            signal_symbol = escape "( x_x)";
            style = "bold red";
            success_style = "bold green";
            failure_style = "bold red";
          };

        sudo = {
          format = "[$symbol]($style)";
          style = "bold yellow";
          symbol = "󱐋";
          disabled = true;
        };
        # keep-sorted end
      };
    };
  };

  flake.tree.nixos.base.starship =
    {
      config,
      system,
      ...
    }:
    let
      bin = getExe self.packages.${system}.starship;
      init = "${bin} init";
      pathFix = "sd '/nix/store/([^\\s])+/starship' ${bin}";
    in
    {
      sessionVariables.STARSHIP_CACHE = "${config.hj.xdg.cache.directory}/starship";
      packages = singleton self.packages.${system}.starship;
      programs = {
        bash.init.starship = ''
          ${init} bash --print-full-init | ${pathFix}
        '';

        zsh.init.starship = ''
          ${init} zsh --print-full-init | ${pathFix}
        '';

        fish.init.starship = ''
          ${init} fish --print-full-init | ${pathFix}
        '';

        nushell.init.starship = ''
          ${init} nu | ${pathFix}
        '';
      };
    };
}
