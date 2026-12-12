root := justfile_directory()

export TYPST_ROOT := root

[private]
default:
    @just --list --unsorted

[private]
init:
    @mkdir -p build

# Compile the template (uses the package from @preview, run `just install @preview` first)
build: init
    typst compile template/main.typ build/main.pdf

# Render the first page of the template as thumbnail.png
thumbnail:
    typst compile -f png --pages 1 --ppi 250 template/main.typ thumbnail.png
    oxipng -o 2 --strip safe --alpha thumbnail.png

# Copy the package to a folder, e.g. `just package ../packages/packages/preview`
package target:
    ./scripts/package.sh "{{target}}"

# Install the package locally (@local or @preview)
install target="@local":
    ./scripts/package.sh "{{target}}"

# Install as @preview and compile the template
test: init
    just install @preview
    typst compile template/main.typ build/main.pdf
