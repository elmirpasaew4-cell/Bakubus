# BakuBus Phase 2 — real fleet, validator, route identity

## Scope

This phase replaces generic placeholder assets with researched, individually identified Baku fleet assets. Do not label a generic model as a specific real bus.

### Vehicle assets to build/source
1. BYD B12 / B12.b — long low-floor single-body electric bus. Reference: official BYD brochure https://www.bydeurope.com/download/brochure/20#page=1
2. BYD B18B / B18.b — articulated electric bus. Reference: official BYD Europe leaflet https://bydeurope.com/download/leaflet/14#page=1
3. BYD B10C04 — 10.5 m electric bus. Reference: https://cv.byd.com/cn/vehicles/B10
4. BMC Procity 12 LF CNG and BMC Neocity 9 CNG — legacy/active Baku fleet variants; exact trim and livery must be checked against reference photos.
5. Isuzu Citibus / other Baku-operated types only after confirming current presence and exact variant.

Asset quality gate for each model:
- correct overall length/width/height, wheelbase, axle positions and body silhouette;
- accurate front/rear fascia, glass, door count/placement, wheel arches, mirrors, destination panels;
- separate wheels, doors, mirrors, wipers and articulated joint where applicable;
- interior: driver cockpit, seats, handrails, validator mounts and passenger area;
- PBR materials, readable textures and mobile LODs;
- asset provenance and explicit redistribution licence recorded in docs/ASSETS.md.

If no redistributable exact mesh is available, commission/build a new mesh from licensed orthographic/photo references. Do not copy a commercial model without permission.

## Validator and fare simulation

Use the real Baku validator appearance as reference, including the black terminal housing, screen, NFC tap target, card pictogram and mounting bracket. Reference photos:
- https://commons.wikimedia.org/wiki/File:BakuBus_Bak%C4%B1KART_payment_device.jpg
- https://commons.wikimedia.org/wiki/File:BakuBus_Bak%C4%B1KART_payment_device_%2895688%29.jpg
- https://commons.wikimedia.org/wiki/File:BakuBus_Bak%C4%B1KART_payment_device_%2822480%29.jpg

The Wikimedia Commons files are CC BY 4.0 according to their file pages; credit the photographer and include the licence if adapted.

In-game validator states: idle, card/NFC detected, accepted, declined, duplicate tap, offline. Simulate fare only; never collect, transmit or store real bank-card data. Include physical BakıKart, local NFC bank-card, Apple Pay and Google Pay visual choices as simulation options.

AYNA announced NFC acceptance on equipped Baku bus routes for local NFC bank cards, Apple Pay and Google Pay (29 Dec 2025): https://ayna.gov.az/az/news/nfc-odenisleri-butun-avtobus-marshrutlarinda-aktivlesdirilib-979

AYNA announced a second validator on M2 express buses (7 Sep 2026), after the earlier M1 rollout: https://ayna.gov.az/az/news/m2-nomreli-ekspres-avtobuslara-ikinci-validator-qurasdirilib-1212
Model validator placement by bus layout; do not put two validators on every bus by default.

## Route signs / destination stencils

Every route sign is data-driven:
- front LED destination panel;
- side panel near front door;
- rear route number panel;
- route number/prefix (e.g. 7A, 108B, M1, E1);
- destination text in Azerbaijani and optional Latin transliteration;
- night brightness, pixel pitch, amber/white LED look and correct aspect ratio.

Do not bake a single route number into the mesh. The sign texture must be generated at runtime from route data and be editable in the route selector.

## Complete route identifier index

The snapshot in data/ayna_route_codes_2026-12-31.json lists route identifiers visible in the AYNA official route map at retrieval time. The official map is the source of truth and may change. The route IDs are not bus fleet numbers or vehicle registration plates.

## Important status

This is an implementation specification and verified route-code snapshot, not a claim that exact vehicle meshes or a real payment terminal have already been modelled or integrated.
