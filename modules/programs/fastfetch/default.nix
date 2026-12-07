{ self, ... }:

{
  flake.wrappers.fastfetch = { wlib, ... }: {
    imports = [ wlib.wrapperModules.fastfetch ];
    settings = {
      logo.type = "small";
      display.separator = " : ";
      modules = [
        {
          type = "title";
          key = "  SYS";
          format = "{2}";
          keyColor = "red";
        }
        {
          type = "os";
          key = "  OS ";
          keyColor = "green";
        }
        {
          type = "kernel";
          key = "  KER";
          keyColor = "yellow";
        }
        {
          type = "shell";
          key = "  SH ";
          keyColor = "blue";
        }
        {
          type = "terminal";
          key = "  TRM";
          keyColor = "magenta";
        }
        { type = "colors"; }
      ];
    };
  };

  flake.tree.nixos.base.fastfetch = {
    imports = [ self.wrappers.fastfetch.install ];
    wrappers.fastfetch = {
      enable = true;
    };
  };
}
