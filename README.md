# SciTeX Rich PDF (<code>scitex-rich-pdf</code>)

<p align="center">
  <a href="https://scitex.ai"><img src="docs/scitex-logo-blue-cropped.png" alt="SciTeX" width="400"></a>
</p>
<p align="center"><b>Embeddable PDF regions, comments, and a synchronized feed.</b></p>
<p align="center">
  <a href="https://scitex-rich-pdf.readthedocs.io/">Full Documentation</a> · <code>uv pip install "scitex-rich-pdf[all]"</code>
</p>

<!-- scitex-badges:start -->
<p align="center">
  <a href="https://pypi.org/project/scitex-rich-pdf/"><img src="https://img.shields.io/pypi/v/scitex-rich-pdf?label=pypi" alt="pypi"></a>
  <a href="https://pypi.org/project/scitex-rich-pdf/"><img src="https://img.shields.io/pypi/pyversions/scitex-rich-pdf?label=python" alt="python"></a>
  <a href="https://scitex-rich-pdf.readthedocs.io/"><img src="https://img.shields.io/readthedocs/scitex-rich-pdf?label=docs" alt="docs"></a>
</p>
<p align="center">
  <a href="https://github.com/scitex-ai/scitex-rich-pdf/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/scitex-ai/scitex-rich-pdf/ci.yml?branch=develop&label=tests" alt="tests"></a>
  <a href="https://codecov.io/gh/scitex-ai/scitex-rich-pdf"><img src="https://img.shields.io/codecov/c/github/scitex-ai/scitex-rich-pdf?label=cov" alt="cov"></a>
</p>
<!-- scitex-badges:end -->

---

## Problem and Solution

| # | Problem | Solution |
|---|---------|----------|
| 1 | **Static PDFs** — readers cannot click a region of a page to see what it means or comment on it. | **Region overlays** — hosts mark regions on any page and attach details, comments and actions to them. |
| 2 | **Split views drift** — a side panel of notes loses track of which part of the PDF it describes. | **Synchronized feed** — clicking a region selects its feed entry, and clicking an entry scrolls to its region. |
| 3 | **Every app rebuilds the viewer** — each application re-implements rendering, coordinates and comment threads. | **One embeddable component** — the host supplies data and permissions through ports; rendering comes from the SciTeX SDK. |

## Quick Start

```js
import { createPdfViewer } from "@scitex/sdk/ui/pdf-viewer";
import { createRichPdfViewer } from "@scitex/rich-pdf";
import "@scitex/rich-pdf/pdf-provider.css";

const viewer = createRichPdfViewer({
  container: pdfElement,
  feedContainer: feedElement,
  createPdfViewer,
  ports: {
    documents: { resolve: resolveDocument },
    overlays: { list: listRegions },
    feed: { list: listEntries, renderEntry: renderEntryDetails },
    events: { emit: handleEvent },
  },
});
await viewer.load(documentKey);
```

The [embedding example](examples/embed.js) starts with an unanchored reading
note, so it works with any PDF.

## Installation

```sh
uv pip install "scitex-rich-pdf[all]"
python -c 'import scitex_rich_pdf; print(scitex_rich_pdf.get_frontend_package_dir())'
```

Use the printed directory as an npm file dependency next to `@scitex/sdk`
0.3.25 or later. Both frontend packages resolve from their Python
distributions; no npm registry is needed.

## Architecture

```mermaid
flowchart TD
  Host["Host application"] -->|Document, region and feed ports| RichPDF["SciTeX Rich PDF"]
  RichPDF -->|PDF rendering and geometry| SDK["SciTeX SDK"]
```

<p align="center"><sub><b>Figure 1.</b> The host owns data, permissions and persistence; Rich PDF owns overlays, comments and the feed; the SDK renders the PDF.</sub></p>

- **Documents.** Pass a document key that names the current revision and call `load` again when it changes. `resolve` returns `id`, `src`, and optional `revision` and `readonly`.
- **Regions.** Each has an `id`, a one-based `page` and a box `[x0, y0, x1, y1]` in bottom-left PDF coordinates. `appearance: "highlight"` marks text or a value; `appearance: "region"` outlines a figure. `ports.preview.render(container, overlay, signal)` fills the dialog that opens on hover or focus.
- **Feed.** Entries have an `id`, a `label`, and optional `overlayId` and `data`. Unanchored entries stay selectable. Hosts handle `overlay-preview`, `overlay-select` and `feed-select` events.
- **Discussion and menus.** Mount `renderPdfDiscussion` in a sidebar with a comment loader and, when posting is allowed, a post callback. `bindPdfContextMenu` adds page actions to the SDK ContextMenu.
- **Pages and bookmarks.** `createPdfNavigation({container, toggle, pdfjs})` shows native PDF bookmarks and lazily rendered thumbnails. Pass its `runtime` to the SDK viewer, forward rendered pages to `pageRendered(page, surface)`, call `finishRender()` after the initial layout, and call `destroy()` during teardown.

Authorization and persistence stay in the host. Call `destroy` to remove the
component and dispose of the renderer. The bundled TypeScript declarations
give the complete interface.

## Three Interfaces

| Interface | Entry point |
| --- | --- |
| Browser module | `@scitex/rich-pdf` exports `createRichPdfViewer` |
| Python API | `scitex_rich_pdf.get_frontend_package_dir()` |
| Skills | `scitex-dev dev skills list --package scitex-rich-pdf --json` |

<p align="center"><sub><b>Table 1.</b> Ways to reach scitex-rich-pdf.</sub></p>

## SciTeX Ecosystem

```mermaid
flowchart LR
    lp["scitex-live-paper"] -->|claim-aware adapter| rp["<b>scitex-rich-pdf</b>"]
    rp -->|PDF rendering| sdk["scitex-sdk"]
    clew["scitex-clew"] -.->|evidence, via live-paper| lp
```

<p align="center"><sub><b>Figure 2.</b> scitex-rich-pdf and the packages it is most often used with.</sub></p>

- **scitex-live-paper** uses Rich PDF as its PDF viewer and adds claim details, evidence graphs and reproduction actions. The provider originated there. See the [paper-workflow architecture](https://scitex-live-paper.readthedocs.io/en/latest/architecture.html).
- **scitex-sdk** renders pages and text/link layers and converts coordinates.
- **scitex-clew** supplies claim evidence to live-paper; Rich PDF never sees it directly.

## Part of SciTeX

`scitex-rich-pdf` is part of [SciTeX](https://scitex.ai).

>Four Freedoms for Research
>
>0. The freedom to **run** your research anywhere — your machine, your terms.
>1. The freedom to **study** how every step works — from raw data to final manuscript.
>2. The freedom to **redistribute** your workflows, not just your papers.
>3. The freedom to **modify** any module and share improvements with the community.
>
>License: AGPL-3.0-only.

<p align="center">
  <a href="https://scitex.ai"><img src="docs/scitex-icon-navy-inverted.png" alt="SciTeX" width="40"></a>
</p>
