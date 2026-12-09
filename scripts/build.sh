#!/usr/bin/env bash

# Exit immediately if a command exits with a non-zero status
set -e

# Define root and main directories
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BOOKS_DIR="${ROOT_DIR}/books"
OUTPUT_DIR="${ROOT_DIR}/build"

# Print usage information
print_help() {
    cat <<EOF
Usage: $(basename "$0") [OPTIONS] [BOOK_NAME]

Compile LaTeX book projects into PDF files in the build/ directory.

Arguments:
  BOOK_NAME     Directory name of a specific book inside books/
                (e.g., con_gli_occhi_chiusi). If omitted, compiles
                all books.

Options:
  --cleanup     Remove intermediate LaTeX build files from build/,
                keeping only .pdf files.
  -h, --help    Show this help message and exit.

Examples:
  ./scripts/$(basename "$0")
  ./scripts/$(basename "$0") con_gli_occhi_chiusi
  ./scripts/$(basename "$0") --cleanup con_gli_occhi_chiusi
EOF
}

# Function to compile a single book project
compile_book() {
    local book_dir="$1"
    local book_name=$(basename "${book_dir}")
    
    if [ ! -f "${book_dir}/main.tex" ]; then
        echo "⚠️ Warning: No main.tex found in ${book_name}, skipping..."
        return
    fi

    echo "========================================"
    echo "🔨 Compiling: ${book_name}"
    echo "========================================"

    # Enter the book directory to handle relative paths correctly
    cd "${book_dir}"

    # Compile with pdflatex, sending build artifacts to the output directory
    # Running twice to ensure proper Table of Contents (TOC) rendering
    pdflatex -interaction=nonstopmode -output-directory="${OUTPUT_DIR}" -jobname="${book_name}" main.tex
    pdflatex -interaction=nonstopmode -output-directory="${OUTPUT_DIR}" -jobname="${book_name}" main.tex

    echo "✅ PDF successfully generated: build/${book_name}.pdf"
    echo ""
}

# Parse command-line arguments
CLEANUP=false
BOOK_ARG=""

for arg in "$@"; do
    case "$arg" in
        -h|--help)
            print_help
            exit 0
            ;;
        --cleanup)
            CLEANUP=true
            ;;
        -*)
            echo "❌ Error: Unknown option '$arg'. Use --help for usage information."
            exit 1
            ;;
        *)
            BOOK_ARG="$arg"
            ;;
    esac
done

# Create the output directory if it doesn't exist
mkdir -p "${OUTPUT_DIR}"

# Main execution logic
if [ -n "${BOOK_ARG}" ]; then
    # If a specific book folder name is passed as an argument
    TARGET_BOOK="${BOOKS_DIR}/${BOOK_ARG}"
    if [ -d "${TARGET_BOOK}" ]; then
        compile_book "${TARGET_BOOK}"
    else
        echo "❌ Error: The book '${BOOK_ARG}' does not exist in the books/ directory."
        exit 1
    fi
else
    # Otherwise, iterate through and compile all books inside books/
    echo "🚀 Starting compilation for all books..."
    for book_path in "${BOOKS_DIR}"/*; do
        if [ -d "${book_path}" ]; then
            compile_book "${book_path}"
        fi
    done
fi

if [ "${CLEANUP}" = true ]; then
    echo "🧹 Cleaning up intermediate build files..."
    find "${OUTPUT_DIR}" -type f ! -name "*.pdf" -delete
fi

echo "🎉 Build process completed successfully!"
