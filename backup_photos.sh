#!/bin/zsh

set -euo pipefail
setopt nonomatch


# Configuration
SOURCE="$HOME/Pictures/"
DESTINATION="/Volumes/PortableSSD/Fotoarchiv/"

# Make sure the external SSD is mounted
if [[ ! -d "/Volumes/PortableSSD" ]]; then
    echo "ERROR: PhotoSSD is not mounted!"
    exit 1
fi

# Make sure the source exists
if [[ ! -d "$SOURCE" ]]; then
    echo "ERROR: Source folder does not exist!"
    exit 1
fi

echo "Starting photo backup..."
echo "From: $SOURCE"
echo "To:   $DESTINATION"

mkdir -p "$DESTINATION"

# One-way, non-destructive backup
rsync \
    -ah \
    --info=progress2 \
    --exclude='Photos Library.photoslibrary/' \
    "$SOURCE" \
    "$DESTINATION"

echo "Backup completed successfully."

echo "Now update the Syncthing Folders:"


for year in {2020..2026}; do
    for dir in "/Users/X/Pictures/$year"/*/output(N); do

        # Skip if directory does not exist or contains no JPG files
        [[ -d "$dir" ]] || continue

        jpgs=("$dir"/*.jpg(N))
        if (( ${#jpgs[@]} == 0 )); then
            echo "WARNING: Skipping empty output directory: $dir"
            continue
        fi

        rsync -ah --info=progress2 "${jpgs[@]}" "/Users/yuri/Pictures/Sync/$year/""
    done
done

echo "Pictures synced successfully."
