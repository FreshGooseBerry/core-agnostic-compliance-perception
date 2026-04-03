# Core-Agnostic Compliance Perception Project Page

This repository hosts the public project page for the paper "Core-Agnostic Compliance Perception for Rigid-Deformable Coupled Objects using Vision-Based Tactile Sensing".

Planned site URL after GitHub Pages is enabled:

`https://freshgooseberry.github.io/core-agnostic-compliance-perception/`

## Repository structure

- `index.html`: single-page paper homepage
- `static/`: published CSS, JavaScript, images, PDFs, and web-optimized videos
- `tools/`: helper scripts for asset preparation
- `reference/`: private manuscript references and source materials, intentionally ignored
- `videos/`: original large videos, intentionally ignored

## Release checklist

- Replace the current arXiv placeholder with the real preprint or PDF link
- Verify venue, publication year, and citation metadata in `index.html`
- Keep only web-optimized assets under `static/`
- Do not commit working directories or original source media

## Local preview

You can preview the site locally with any static file server, for example:

```powershell
python -m http.server 8000
```

Then open `http://localhost:8000`.

## GitHub Pages deployment

1. Push the repository to the `main` branch.
2. In GitHub, open `Settings` -> `Pages`.
3. Set `Source` to `Deploy from a branch`.
4. Select branch `main` and folder `/ (root)`.
5. Save and wait for the site to publish.

GitHub Pages will then serve `index.html` from the repository root.
