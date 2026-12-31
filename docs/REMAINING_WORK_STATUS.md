# Remaining fleet and asset work

## Completed in this pass

- Expanded the BakuBus seed registry to 42 public-source vehicle records.
- Expanded the Xaliq Faiqoğlu seed registry to 50 public-source vehicle records.
- Added an in-game FLEET browser that reads both JSON files and displays fleet number, registration plate, model and operator.
- Added explicit warning in the HUD: `3D MODEL: GENERIC PLACEHOLDER`. The catalog browser does not pretend that the generic mesh is the selected real bus.
- Added a conditional second validator visual for M1 and M2, positioned as a middle-door unit. AYNA confirmed the second reader rollout on M1 and M2.
- Recorded the officially announced batch of 150 locally produced BYD electric buses delivered to BakuBus in March 2026, without inventing individual fleet numbers or plates.

## Evidence and limits

### BakuBus

Fotobus' BakuBus listing currently exposes a partial set of fleet numbers, plates and models. It is community-maintained, not an official operator export. The public page does not establish a complete current fleet list.

### Xaliq Faiqoğlu

Fotobus' current statistics snapshot reports 86 vehicles in the active fleet list and 88 total including historical entries. This repository contains a partial seed (50 records), not the full register. Some rows may represent historical transfers, renumbering or retired vehicles.

### New BYD buses

AZCON's official 5 March 2026 announcement confirms 150 locally produced BYD electric buses. It does not publish all 150 fleet numbers, registration plates, or individual depot assignments. These are represented as a batch-level fact only.

### Validator layout

AYNA's 7 September 2026 announcement confirms a second validator on M2 express buses, allowing boarding through both front and middle doors. The in-game second validator is a functional visual approximation, not a scan or exact model of the production unit. Device serial numbers are not publicly listed in the cited announcement and are not fabricated.

### Garages and numbering

Added `data/baku_garages_and_operators.json` with publicly listed facilities such as Zığ, Koroğlu, Avtovağzal, Alatava, Yasamal and Albalılıq, plus route associations from BusCloud. The Koroğlu depot's existence and capacity are also supported by a 2016 official presidential-site release. These route associations do not prove per-vehicle depot assignment.

The prefixes Z=67, Koroğlu=15, and Xaliq Faiqoğlu=10 were supplied by the user and are retained as unverified fleet-number mapping hints. A route number such as 67 must not be confused with a fleet number such as 67-227, and a registration-plate prefix is not the same as either. Do not automatically assign every vehicle to a garage based only on the prefix. A registration plate prefix is not the same as a fleet number.

## Remaining work

- The 3D asset manifest now includes Zhongtong LCK6105HGC Fashion, reported on route 67 in February 2026.

1. Obtain official or individually corroborated fleet number/registration pairs for the missing vehicles.
2. Verify depot assignment for every individual vehicle, including examples 67 227 and 15 200.
3. Expand Xaliq Faiqoğlu from the 50-record seed toward the 86 active entries in the current community-maintained statistics, marking uncertain/historical entries.
4. Identify and license exact 3D meshes for BYD B12/B18B/B10C04, BMC Procity/Neocity, Isuzu, Daewoo and other in-service types.
5. Replace the generic bus mesh only after each exact asset is verified for model identity, game-engine compatibility and redistribution rights.
6. Replace validator approximation after matching official reference photos and dimensions; do not claim device serial numbers without evidence.
7. Run Android export and inspect the APK on device. A successful source commit is not proof of a successful or installable APK.

## Sources

- BakuBus fleet listing: https://fotobus.msk.ru/depot/25267?serv=0
- Xaliq Faiqoğlu fleet listing: https://fotobus.msk.ru/depot/26149
- AZCON official announcement of 150 BYD electric buses: https://azcon.gov.az/en/press-release/a-new-bus-park-belonging-to-bakubus-llc-has-been-commissioned-64
- AYNA official M2 second-validator announcement: https://ayna.gov.az/az/news/m2-nomreli-ekspres-avtobuslara-ikinci-validator-qurasdirilib-1212
- AYNA vehicle identification marking rules: https://nk.gov.az/uploads/doc/docs/old/ac13aa7baab04ea8dde4082e3eb92cfd.pdf#page=5
