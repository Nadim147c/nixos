let wallpaper_dir: string = xdg-base-dir user-pictures | path join "wallpapers"
let rong_cache: string = xdg-base-dir cache-file "rong"
let quickshell_cache: string = xdg-base-dir cache-file "quickshell" | path join "wallpapers"

mkdir $wallpaper_dir $quickshell_cache

let format = {|filename|
  # rong hashes the absolute path without resolving symlinks
  let hash: string = $filename | hash md5
  let preview: string = $quickshell_cache | path join $"($hash).jpg"
  let quantized: string = $rong_cache | path join $"($hash).json"

  if not ($preview | path exists) {
    let result = ^magick $"($filename)[0]" -auto-orient -thumbnail x120 $preview | complete
    if $result.exit_code != 0 { return null }
  }

  # no cache until rong has processed this wallpaper once
  let color: string = try {
    open $quantized | get celebi | transpose color count | sort-by count --reverse | get 0.color
  } catch {
    "#222222"
  }

  print ({filename: $filename preview: $preview color: $color} | to json --raw)
}

ls $wallpaper_dir
| where  type in [file symlink] and name =~ '(?i)\.(png|jpe?g|webp)$'
| sort-by modified --reverse
| get name
| each $format
| ignore
