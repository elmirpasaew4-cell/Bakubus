# BakuBus — asset plan

## Real vehicle references

- BYD B10C04: official BYD Commercial Vehicle specification page lists 10,500 × 2,550 × 3,270 mm and model variant B10C04: https://cv.byd.com/cn/vehicles/B10
- BYD B18.b: official BYD Europe leaflet and product information: https://bydeurope.com/download/leaflet/14#page=1
- BYD B12.b: official BYD Europe brochure: https://www.bydeurope.com/download/brochure/20#page=1

## Model policy

Do not label generic meshes as exact BYD models. Exact branded bus meshes must be obtained with a license that permits redistribution inside a game. Until such assets are licensed, the game may use clearly-labelled generic CC0 buses as temporary traffic/testing assets only.

Potential CC0 generic 12 m electric city bus source:
https://www.innerscene.com/tools/library/3d-parts/battery-electric-city-bus-12-m-ec35c670

The source page states GLB format and CC0 dedication. Verify the downloadable file and retain source/license notes before packaging.

## Target exact fleet

- BYD B12 / B12.b
- BYD B18B / B18.b articulated
- BYD B10C04
- Additional Baku fleet models to be researched and licensed individually.


## Baku markings and route-board stencils

The project now contains vector templates in `assets/stencils/` and a machine-readable specification in `data/baku_stencil_spec.json`.

Reference: Azerbaijan Cabinet of Ministers Decision No. 73 (4 March 2019), official PDF:
https://www.bakubus.az/uploads/articles/16898559072019-73.pdf

Relevant requirements in the document:
- Entrance marking `Giriş`: green; nominal sign graphic 200 × 200 mm, upward arrow.
- Exit marking `Çıxış`: red; prohibition circle 500 mm diameter with 200 mm white bar.
- Front route board: at least 900 × 200 mm; route number and origin/destination; Bookman type reference.
- Right-side route board: 900 × 270 mm; route number, origin/destination and principal intermediate stops.
- Rear and left-side route number board: 350 × 220 mm.
- BNA / identification plate reference: 300 × 130 mm; the 2019 document is a historical regulatory reference, so confirm current operator branding before finalizing every livery.

The procedural bus factory now places the green entrance marking on the front passenger door and red exit markings on the remaining passenger doors. This is a first integration pass: final decal size, orientation and exact mounting positions must be adjusted per real bus mesh and door layout. Route-board SVGs are templates, not yet the final per-route textures.

## OMSI asset research

- Blender OMSI O3D importer/exporter tooling is a conversion utility, not a bus model library.
- openOMSI is a simulator/reimplementation and explicitly ships without vehicle content.
- No exact, redistributable BYD B10/B10B/B12B/B18B/K9UD/K9UE or Baku-spec BMC model has yet been verified in the public GitHub search.
- Never import protected/encrypted assets by bypassing protection. Prefer creator-authorized, unencrypted assets with redistribution rights, or build original meshes from documented dimensions and reference photography.
