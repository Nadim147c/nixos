def main [
  wallpaper?: string
  --color (-c): string
] {
  let wallpaper_dir: string = xdg-base-dir user-pictures | path join "wallpapers"

  let selected = if $wallpaper != null {
    $wallpaper
  } else {
    find_wallpaper $wallpaper_dir
  }
  # absolute, but keep symlinks: rong hashes the path this way
  let input = $selected | path expand --no-symlink

  # without this, `touch` would create an empty file on a typo
  if not ($input | path exists) {
    error make {msg: $"Wallpaper not found: ($input)"}
  }

  print $"Setting wallpaper ($input)"

  # update the wallpapers timestamp (used for quickshell sorting)
  touch $input

  # split on ", " so negative multi-monitor coordinates keep their sign
  hyprctl cursorpos | str trim | split row ", " | qs-wallpaper setCursor ...$in
  qs-wallpaper set $input

  if $color != null {
    rong image --source-color $color -v $input
  } else {
    rong image -v $input
  }
}

def find_wallpaper [wallpaper_dir: string] {
  let current = try { open ~/.local/state/quickshell/wallpaper.txt | str trim } catch { "" }
  mkdir $wallpaper_dir

  let all = fd --type file --type symlink '\.(png|jpe?g|webp)$' $wallpaper_dir | lines
  if ($all | is-empty) {
    error make {msg: $"No wallpapers in ($wallpaper_dir)"}
  }

  let others = $all | where  {|it| $it != $current }
  if ($others | is-empty) { $all | first } else { $others | shuffle | first }
}
