#!/bin/bash

# Script name: resize_image.sh
# Description: Changes the height of an image to 6 cm while maintaining proportions.
# Required tool: ImageMagick (convert or magick)

# Check if an argument is provided
if [ -z "$1" ]; then
    echo "Usage: $0 <path_to_image> [fallback_dpi]"
    echo "Example: $0 photo.jpg 300"
    exit 1
fi

INPUT_FILE="$1"
OUTPUT_FILE="resized_$(basename "$INPUT_FILE")"
TARGET_CM=6

# Fallback DPI if the image does not have DPI (default is 300)
DEFAULT_DPI=${2:-300}

# 1. Check the image DPI using identify (part of ImageMagick)
IMAGE_DPI=$(identify -format "%x" "$INPUT_FILE" 2>/dev/null | cut -d'x' -f1 | tr -d '\n')

if [ -z "$IMAGE_DPI" ] || ! [[ "$IMAGE_DPI" =~ ^[0-9]+$ ]]; then
    # If DPI is not available or invalid, use the fallback DPI
    DPI_USED=$DEFAULT_DPI
    echo "⚠️ DPI not detected in file '$INPUT_FILE' or it is invalid. Using fallback DPI: $DPI_USED"
else
    DPI_USED=$IMAGE_DPI
    echo "✅ Detected DPI in file '$INPUT_FILE': $DPI_USED"
fi

# 2. Calculate the target height in pixels
# 6 cm * (DPI / 2.54 cm/inch) = target_height_pixels
# Using bc for floating-point calculations
TARGET_INCHES=$(echo "scale=4; $TARGET_CM / 2.54" | bc)
TARGET_PIXELS=$(echo "scale=0; $TARGET_INCHES * $DPI_USED / 1" | bc)

echo "Target physical height: ${TARGET_CM} cm"
echo "Target height in pixels (at ${DPI_USED} DPI): ${TARGET_PIXELS}"

# 3. Resize the image
# Using -resize x<height_in_pixels>!
# -resize x${TARGET_PIXELS} maintains proportions and sets the height to ${TARGET_PIXELS}.
# You can use 'magick' instead of 'convert' if using a newer version of ImageMagick
if command -v magick &> /dev/null; then
    MAGICK_CMD="magick"
else
    MAGICK_CMD="convert"
fi

$MAGICK_CMD "$INPUT_FILE" -resize x"${TARGET_PIXELS}" "$OUTPUT_FILE"

if [ $? -eq 0 ]; then
    echo "---"
    echo "Successfully resized '$INPUT_FILE'."
    echo "New file: **$OUTPUT_FILE**"
    echo "Command used: $MAGICK_CMD \"$INPUT_FILE\" -resize x\"${TARGET_PIXELS}\" \"$OUTPUT_FILE\""
else
    echo "---"
    echo "❌ An error occurred while resizing."
fi