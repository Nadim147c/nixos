{
  self,
  inputs,
  lib,
  ...
}:

{
  perSystem = { self', pkgs, ... }: {
    packages.batman = inputs.wrappers.lib.wrapPackage {
      inherit pkgs;
      package = pkgs.bat-extras.batman;
      prefixVar = lib.singleton [
        "PATH"
        ":"
        (lib.makeBinPath [ self'.packages.bat ])
      ];
    };

    packages.bat_plus = inputs.wrappers.lib.wrapPackage {
      inherit pkgs;
      binName = "bat+";
      package = self'.packages.bat;
      filesToExclude = [ "bin/bat" ];
      appendFlag = [
        "--plain"
        "--color=always"
        "--pager="
      ];
    };

    packages.bat = inputs.wrappers.lib.wrapPackage (
      let
        nuSystex = pkgs.fetchFromGitHub {
          owner = "kurokirasama";
          repo = "nushell_sublime_syntax";
          rev = "8a1bb9205859d0c2f362c6c5a2b7ef1a7a87c387";
          hash = "sha256-2A7c6/FOsOyzyGAshZJZvZ/m5w1cKj7uckB+pzdlr3M=";
        };
        enkiThemes = pkgs.fetchFromGitHub {
          owner = "enkia";
          repo = "enki-theme";
          rev = "0b629142733a27ba3a6a7d4eac04f81744bc714f";
          hash = "sha256-Q+sac7xBdLhjfCjmlvfQwGS6KUzt+2fu+crG4NdNr4w=";
        };
        configDir = "${placeholder "out"}/app/config";
        cacheDir = "${placeholder "out"}/app/cache";
      in
      {
        inherit pkgs;
        package = pkgs.bat;
        env = {
          BAT_CONFIG_DIR = configDir;
          XDG_CACHE_HOME = cacheDir;
          BAT_THEME = "Enki-Tokyo-Night";
        };
        buildCommand = {
          batBuild = /* bash */ ''
            export BAT_CONFIG_DIR=${configDir};
            export XDG_CACHE_HOME=${cacheDir}

            mkdir -p ${configDir}/{syntaxes,themes} ${cacheDir}

            find ${nuSystex} -iname '*.sublime-syntax' -exec ln -s {} ${configDir}/syntaxes/ \;
            find ${enkiThemes} -iname '*.tmTheme' -exec ln -s {} ${configDir}/themes/ \;

            # Bat cache are always immutable and only changes on 'cache' command
            ${lib.getExe pkgs.bat} cache --build
          '';
        };
      }
    );
  };

  flake.tree.nixos.base.bat =
    { system, ... }:
    {
      environment.shellAliases.cat = lib.getExe self.packages.${system}.bat;
      packages = with self.packages.${system}; [
        bat
        bat_plus
        batman
      ];
    };
}
