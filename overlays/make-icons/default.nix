inputs: final: prev: {
  makeIcons =
    name: inputImage:
    final.runCommand "${name}-icons"
      {
        nativeBuildInputs = [ final.imagemagickBig ];
        src = inputImage;
      }
      ''
        sizes=(16 24 32 48 64 96 128 256 512)

        for size in "''${sizes[@]}"; do
          dir="$out/share/icons/hicolor/''${size}x''${size}/apps"
          mkdir -p "$dir"
          magick "$src[0]" \
            -background none \
            -alpha on \
            -resize "''${size}x''${size}" \
            -gravity center \
            -extent "''${size}x''${size}" \
            "PNG32:$dir/${name}.png"
        done

        mkdir -p "$out/share/icons/hicolor/scalable/apps"
        case "$src" in
          *.svg)
            cp "$src" "$out/share/icons/hicolor/scalable/apps/${name}.svg"
            ;;
        esac

        mkdir -p "$out/share/pixmaps"
        magick "$src[0]" \
          -background none \
          -alpha on \
          -resize 256x256 \
          -gravity center \
          -extent 256x256 \
          "PNG32:$out/share/pixmaps/${name}.png"

        magick "$src[0]" \
          -background none \
          -alpha on \
          -resize 256x256 \
          "$out/share/pixmaps/${name}.ico"
      '';
}
