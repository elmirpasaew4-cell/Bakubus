# BakuBus

Android bus-driving simulator project for Godot 4.4.1.

Target device: Samsung Galaxy S25.

## Current vehicle selector

The `MODELS` button now rebuilds the visible 3D vehicle preview from the selected catalogue entry. The procedural preview changes its overall length class, short/standard/articulated body layout, door count and wheel/axle arrangement. The player collision length is updated with the selected model.

## Important accuracy note

These are **procedural gameplay previews**, not verified factory-accurate meshes. They are not to be presented as exact BYD, BMC, Golden Dragon or other manufacturer models. Exact brand-specific 3D assets still require reference photography/measurements and a redistribution licence that permits packaging in the APK. The catalogue and asset manifest track that work separately.

## Project structure

- `scripts/main.gd` — driving, camera, HUD and model selection.
- `scripts/bus_model_factory.gd` — procedural vehicle preview generator.
- `data/baku_bus_model_catalog.json` — model catalogue and verification notes.
- `data/bus_3d_asset_manifest.json` — exact asset acquisition and acceptance checklist.
- `.github/workflows/android-apk.yml` — Android export workflow.

## Build

Android APK is produced by the GitHub Actions workflow. A successful build is not considered delivered until the release asset is checked and its download URL is verified.
