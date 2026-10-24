#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/.."

SRC="Master Sampler/Assets.xcassets/Wallpapers"
DST="Master Sampler/Assets.xcassets/WallpaperThumbnails"
SIZE=320

for set_dir in "$SRC"/bg_*.imageset; do
	name=$(basename "$set_dir" .imageset)

	if [ "$name" = "bg_41" ]; then
		continue
	fi

	src="$set_dir/$name.jpg"

	if [ ! -f "$src" ]; then
		echo "skip $name (no source image)"
		continue
	fi

	out_dir="$DST/${name}_thumb.imageset"
	mkdir -p "$out_dir"
	tmp="$out_dir/.tmp.jpg"

	cp "$src" "$tmp"

	dims=$(sips -g pixelWidth -g pixelHeight "$tmp")
	width=$(echo "$dims" | awk '/pixelWidth/ {print $2}')
	height=$(echo "$dims" | awk '/pixelHeight/ {print $2}')

	min=$width
	if [ "$height" -lt "$width" ]; then
		min=$height
	fi

	sips --cropToHeightWidth "$min" "$min" "$tmp" >/dev/null
	sips --resampleHeightWidth "$SIZE" "$SIZE" "$tmp" >/dev/null
	sips --setProperty format jpeg --setProperty formatOptions 80 "$tmp" >/dev/null

	mv "$tmp" "$out_dir/${name}_thumb.jpg"

	cat > "$out_dir/Contents.json" <<JSON
{
  "images" : [
    {
      "filename" : "${name}_thumb.jpg",
      "idiom" : "universal",
      "scale" : "1x"
    },
    {
      "idiom" : "universal",
      "scale" : "2x"
    },
    {
      "idiom" : "universal",
      "scale" : "3x"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
JSON

	echo "done $name -> ${name}_thumb"
done
