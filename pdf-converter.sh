#!/bin/bash

# Rails Audit PDF Converter Script
# Converts markdown audit report to PDF using available tools

set -e

INPUT_FILE="$1"
OUTPUT_FILE="$2"

if [ -z "$INPUT_FILE" ] || [ -z "$OUTPUT_FILE" ]; then
    echo "Usage: $0 <input.md> <output.pdf>"
    exit 1
fi

if [ ! -f "$INPUT_FILE" ]; then
    echo "Error: Input file '$INPUT_FILE' not found"
    exit 1
fi

echo "Converting $INPUT_FILE to $OUTPUT_FILE..."

# Try Marp (best for presentation decks)
if command -v marp &> /dev/null; then
    echo "Using Marp..."
    marp "$INPUT_FILE" --pdf --allow-local-files -o "$OUTPUT_FILE"
    echo "✓ PDF generated successfully with Marp"
    exit 0
fi

# Try Pandoc with Beamer (good for presentations)
if command -v pandoc &> /dev/null; then
    echo "Using Pandoc..."
    pandoc "$INPUT_FILE" \
        -t beamer \
        --pdf-engine=pdflatex \
        -V theme:default \
        -V colortheme:default \
        -V fontsize=11pt \
        -o "$OUTPUT_FILE" 2>/dev/null || \
    pandoc "$INPUT_FILE" \
        -f markdown \
        -t pdf \
        --pdf-engine=pdflatex \
        -V geometry:margin=1in \
        -o "$OUTPUT_FILE"
    echo "✓ PDF generated successfully with Pandoc"
    exit 0
fi

# Try mdpdf
if command -v mdpdf &> /dev/null; then
    echo "Using mdpdf..."
    mdpdf "$INPUT_FILE" "$OUTPUT_FILE"
    echo "✓ PDF generated successfully with mdpdf"
    exit 0
fi

# Try markdown-pdf (npm package)
if command -v markdown-pdf &> /dev/null; then
    echo "Using markdown-pdf..."
    markdown-pdf "$INPUT_FILE" -o "$OUTPUT_FILE"
    echo "✓ PDF generated successfully with markdown-pdf"
    exit 0
fi

# Try grip + wkhtmltopdf
if command -v grip &> /dev/null && command -v wkhtmltopdf &> /dev/null; then
    echo "Using Grip + wkhtmltopdf..."
    TEMP_HTML=$(mktemp).html
    grip "$INPUT_FILE" --export "$TEMP_HTML" --quiet
    wkhtmltopdf "$TEMP_HTML" "$OUTPUT_FILE"
    rm "$TEMP_HTML"
    echo "✓ PDF generated successfully with Grip + wkhtmltopdf"
    exit 0
fi

# No converter available
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "⚠️  No PDF converter found!"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "To generate PDF reports, install one of:"
echo ""
echo "1. Marp (Recommended for presentations):"
echo "   npm install -g @marp-team/marp-cli"
echo ""
echo "2. Pandoc:"
echo "   brew install pandoc          # macOS"
echo "   sudo apt-get install pandoc  # Linux"
echo ""
echo "3. mdpdf:"
echo "   npm install -g mdpdf"
echo ""
echo "4. Grip + wkhtmltopdf:"
echo "   pip install grip"
echo "   brew install wkhtmltopdf     # macOS"
echo ""
echo "The markdown report is still available at:"
echo "   $INPUT_FILE"
echo ""
exit 1
