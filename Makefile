# Program used to compile the LaTeX document.
TEX := pdflatex

# Source and output directories.
SRC_DIR := src
BUILD_DIR := build

# Main .tex file, without extension.
# This corresponds to src/main.tex.
MAIN := main

# Final output name, without extension.
# This lets the project produce a nicely named PDF rather than main.pdf.
OUT := summa-contra-intellegentiam-facticiam

# Final output PDF path.
OUT_PDF := $(BUILD_DIR)/$(OUT).pdf

# pdflatex flags:
#
# -interaction=nonstopmode
#   Keep compiling after non-fatal errors instead of stopping for terminal input.
#
# -halt-on-error
#   But stop immediately on actual errors. Good for Makefiles and CI.
#
# -file-line-error
#   Print errors as file:line:error, which is easier to jump to in editors.
#
# -output-directory=../build
#   Since we compile from inside src/, the build directory is one level up.
#
# -jobname=$(OUT)
#   Name the output PDF summa-contra-intellegentiam-facticiam.pdf
#   instead of main.pdf.
TEXFLAGS := -interaction=nonstopmode \
            -halt-on-error \
            -file-line-error \
            -output-directory=../$(BUILD_DIR) \
            -jobname=$(OUT)

# All TeX source files.
# If any of these change, make will rebuild the PDF.
TEX_FILES := $(shell find $(SRC_DIR) -name '*.tex')

# Bibliography files, if you add any later.
# This is harmless even if no .bib files exist yet.
BIB_FILES := $(shell find . -name '*.bib' -not -path './$(BUILD_DIR)/*')

# Phony targets are commands, not real files.
.PHONY: all pdf clean distclean open

# Default target.
all: pdf

# Human-friendly alias.
pdf: $(OUT_PDF)

# Build the PDF.
#
# We cd into src/ before compiling so that \input{preamble},
# \input{frontmatter/title}, etc. work cleanly from main.tex.
#
# We run pdflatex three times because tables of contents, references,
# and labels often need multiple passes to settle.
$(OUT_PDF): $(TEX_FILES) $(BIB_FILES) | $(BUILD_DIR)
	cd $(SRC_DIR) && $(TEX) $(TEXFLAGS) $(MAIN).tex
	cd $(SRC_DIR) && $(TEX) $(TEXFLAGS) $(MAIN).tex
	cd $(SRC_DIR) && $(TEX) $(TEXFLAGS) $(MAIN).tex

# Ensure build/ exists before compiling.
$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

# Open the compiled PDF.
# xdg-open works on most Linux desktop environments.
open: pdf
	xdg-open $(OUT_PDF) >/dev/null 2>&1 &

# Remove auxiliary build files but keep the final PDF.
clean:
	rm -f $(BUILD_DIR)/*.aux \
	      $(BUILD_DIR)/*.bbl \
	      $(BUILD_DIR)/*.bcf \
	      $(BUILD_DIR)/*.blg \
	      $(BUILD_DIR)/*.fdb_latexmk \
	      $(BUILD_DIR)/*.fls \
	      $(BUILD_DIR)/*.log \
	      $(BUILD_DIR)/*.out \
	      $(BUILD_DIR)/*.run.xml \
	      $(BUILD_DIR)/*.toc

# Remove the whole build directory, including the PDF.
distclean:
	rm -rf $(BUILD_DIR)
