
#!/bin/sh

printf "song id: "
read -r id

printf "display name: "
read -r display

printf "artist: "
read -r artist

printf "bpm: "
read -r bpm

printf "charter: "
read -r charter

printf "youtube url: "
read -r url

dir="files/songs/$id"

if [ -d "$dir" ]; then
    printf "%s already exists, overwrite? (y/n): " "$dir"
    read -r answer
    [ "$answer" = "y" ] || exit 0
fi

mkdir -p "$dir"

echo "downloading video..."
yt-dlp -f "bv*[height<=720][ext=mp4]/bv*[height<=720]" \
    --recode-video mp4 \
    -o "$dir/video.%(ext)s" "$url" || exit 1

echo "downloading audio..."
yt-dlp -x --audio-format vorbis \
    -o "$dir/audio.%(ext)s" "$url" || exit 1

echo "downloading thumbnail..."
yt-dlp --skip-download --write-thumbnail \
    --convert-thumbnails png \
    -o "$dir/background.%(ext)s" "$url" || exit 1

mv "$dir"/*.png "$dir/background.png" 2>/dev/null

safe_display=$(printf '%s' "$display" | sed 's/\\/\\\\/g; s/"/\\"/g')
safe_id=$(printf '%s' "$id" | sed 's/\\/\\\\/g; s/"/\\"/g')

cat > "$dir/chart.json" <<EOF
{
    "name": "$safe_id",
    "displayName": "$safe_display",
	"metadata": {
		"artist": "$artist",
		"charter": "$charter"
	},
    "bpm": $bpm,
    "notes": []
}
EOF

echo "done!"
