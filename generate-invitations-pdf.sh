#!/bin/bash

# Script name: generate-invitations-pdf.sh
# Description: Generates a PDF from an AsciiDoc file using a custom theme 
#              to set the minimum table height to 8 cm.
# Required tool: asciidoctor-pdf (Ruby gem)

INPUT_ADOC="example.adoc"
THEME_FILE="my-adoc-theme.yml"
OUTPUT_PDF="invitations.pdf"

# Check if the required files exist
if [ ! -f "$INPUT_ADOC" ]; then
    echo "❌ Error: Input AsciiDoc file not found: $INPUT_ADOC"
    echo "Make sure the file '$INPUT_ADOC' exists."
    exit 1
fi

if [ ! -f "$THEME_FILE" ]; then
    echo "❌ Error: Theme file not found: $THEME_FILE"
    echo "Make sure the file '$THEME_FILE' exists."
    exit 1
fi

echo "---"
echo "Starting PDF generation..."
echo "Input file: $INPUT_ADOC"
echo "Theme file: $THEME_FILE"

# Perform the conversion
asciidoctor-pdf \
  -r asciidoctor-pdf \
  -a pdf-theme="$THEME_FILE" \
  -o "$OUTPUT_PDF" \
  "$INPUT_ADOC"

# Check the exit code
if [ $? -eq 0 ]; then
    echo "---"
    echo "✅ Successfully generated the PDF file: **$OUTPUT_PDF**"
else
    echo "---"
    echo "❌ An error occurred while generating the PDF. Check the 'asciidoctor-pdf' installation."
fi 

