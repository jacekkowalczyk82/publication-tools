#!/bin/bash

# Nazwa skryptu: resize_image.sh
# Opis: Zmienia wysokość obrazka na 6 cm, zachowując proporcje.
# Wymagane narzędzie: ImageMagick (convert lub magick)

# Sprawdzenie, czy podano argument
if [ -z "$1" ]; then
    echo "Użycie: $0 <sciezka_do_obrazka> [dpi_awaryjne]"
    echo "Przykład: $0 photo.jpg 300"
    exit 1
fi

INPUT_FILE="$1"
OUTPUT_FILE="resized_$(basename "$INPUT_FILE")"
TARGET_CM=6

# Awaryjne DPI, jeśli obraz nie ma DPI (domyślnie 300)
DEFAULT_DPI=${2:-300}

# 1. Sprawdzenie DPI obrazu za pomocą identify (część ImageMagick)
IMAGE_DPI=$(identify -format "%x" "$INPUT_FILE" 2>/dev/null | cut -d'x' -f1 | tr -d '\n')

if [ -z "$IMAGE_DPI" ] || ! [[ "$IMAGE_DPI" =~ ^[0-9]+$ ]]; then
    # Jeśli DPI nie jest dostępne lub jest nieprawidłowe, użyj awaryjnego
    DPI_USED=$DEFAULT_DPI
    echo "⚠️ Nie wykryto DPI w pliku '$INPUT_FILE' lub jest nieprawidłowe. Używam awaryjnego DPI: $DPI_USED"
else
    DPI_USED=$IMAGE_DPI
    echo "✅ Wykryto DPI w pliku '$INPUT_FILE': $DPI_USED"
fi

# 2. Obliczenie docelowej wysokości w pikselach
# 6 cm * (DPI / 2.54 cm/inch) = docelowa_wysokosc_pikseli
# Używamy bc do operacji na liczbach zmiennoprzecinkowych
TARGET_INCHES=$(echo "scale=4; $TARGET_CM / 2.54" | bc)
TARGET_PIXELS=$(echo "scale=0; $TARGET_INCHES * $DPI_USED / 1" | bc)

echo "Docelowa wysokość fizyczna: ${TARGET_CM} cm"
echo "Docelowa wysokość w pikselach (przy ${DPI_USED} DPI): ${TARGET_PIXELS}"

# 3. Zmiana rozmiaru obrazu
# Używamy -resize x<wysokosc_w_pikselach>!
# -resize x${TARGET_PIXELS} zachowuje proporcje i ustawia wysokość na ${TARGET_PIXELS}.
# Możesz użyć 'magick' zamiast 'convert' jeśli używasz nowszej wersji ImageMagick
if command -v magick &> /dev/null; then
    MAGICK_CMD="magick"
else
    MAGICK_CMD="convert"
fi

$MAGICK_CMD "$INPUT_FILE" -resize x"${TARGET_PIXELS}" "$OUTPUT_FILE"

if [ $? -eq 0 ]; then
    echo "---"
    echo "Pomyślnie zmieniono rozmiar '$INPUT_FILE'."
    echo "Nowy plik: **$OUTPUT_FILE**"
    echo "Użyto polecenia: $MAGICK_CMD \"$INPUT_FILE\" -resize x\"${TARGET_PIXELS}\" \"$OUTPUT_FILE\""
else
    echo "---"
    echo "❌ Wystąpił błąd podczas zmiany rozmiaru."
fi