#!/usr/bin/env bash
# Refresh the checked-in Sphinx bundle using the installed package and docs extra.
set -euo pipefail

BUNDLE="$1"
[[ "$BUNDLE" == src/scitex_rich_pdf/_sphinx_html ]] || {
    echo "::error::unexpected documentation bundle: $BUNDLE"
    exit 1
}

STAGING="$(mktemp -d)"
trap 'rm -rf "$STAGING"' EXIT
sphinx-build -b html -W --keep-going -d "$STAGING/doctrees" docs/sphinx "$STAGING/html"

python - "$STAGING/html" "$BUNDLE" <<'PY'
import re
import sys
from importlib.metadata import distribution
from pathlib import Path
from shutil import copyfile, rmtree

html, previous = map(Path, sys.argv[1:])
static = html / "_static"
(html / ".buildinfo").unlink()
rmtree(html / "_sources", ignore_errors=True)
for asset in static.rglob("*"):
    if asset.is_file() and (
        asset.suffix in {".eot", ".otf", ".ttf", ".woff", ".woff2"}
        or (asset.parent.name == "fonts" and asset.suffix == ".svg")
    ):
        asset.unlink()
for font_dir in static.rglob("fonts"):
    if font_dir.is_dir() and not any(font_dir.iterdir()):
        font_dir.rmdir()

for css_path in (static / "css").glob("*.css"):
    css = css_path.read_text(encoding="utf-8")
    css = re.sub(r"@font-face\s*\{[^}]*\}", "", css)
    if css_path.name == "theme.css":
        css += (
            '\n.wy-nav-top i.fa-bars::before{font-family:sans-serif;content:"☰"}'
            '\n.wy-breadcrumbs a.icon-home::before,.wy-side-nav-search a.icon-home::before'
            '{font-family:sans-serif;content:"⌂"}\n'
        )
    css_path.write_text(css, encoding="utf-8")

for name in ("sphinx-rtd-theme", "Sphinx", "Pygments"):
    package = distribution(name)
    license_file = next(path for path in package.files if path.name in {"LICENSE", "LICENSE.rst"})
    copyfile(package.locate_file(license_file), static / f"LICENSE-{name}.txt")

# These JavaScript assets are copied from Sphinx's vendored libraries.
for name in ("jquery", "snowball"):
    notice = f"LICENSE-{name}.txt"
    copyfile(previous / "_static" / notice, static / notice)

for asset in html.rglob("*"):
    if asset.is_file() and re.search(rb"/(?:home|scratch)/", asset.read_bytes()):
        sys.exit(f"Machine path in {asset.relative_to(html)}")
(html / ".nojekyll").touch()
PY

test -s "$STAGING/html/index.html"
rm -rf "$BUNDLE"
mv "$STAGING/html" "$BUNDLE"
