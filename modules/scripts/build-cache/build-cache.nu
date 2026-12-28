def main [] {
  let packages = iets eval .#packages.x86_64-linux --json
    | ignore --stderr
    | from json
    | columns
    | where  {|it| $it !~ "impure|neovim|dseg_v046|electroharmonix|google-fonts|pixelarticons" }

  print $packages

  let to_build = $packages
    | each {|pkg|
      let attr = $".#packages.x86_64-linux.($pkg)"
      let drvs = iets build --dry-run --json $attr
        | ignore --stderr
        | from json
        | get willBuild

      {pkg: $pkg attr: $attr drvs: $drvs}
    }
    | where  {|row| ($row.drvs | is-not-empty) }

  print ($to_build | select pkg drvs)

  nix build ...$to_build.attr
}
